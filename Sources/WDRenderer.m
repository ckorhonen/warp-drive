#import "WDRenderer.h"
#import <simd/simd.h>

@implementation WDRenderer {
    id<MTLCommandQueue> _queue;
    id<MTLRenderPipelineState> _sky;
    id<MTLRenderPipelineState> _stars;
    id<MTLTexture> _horizon;
    id<MTLTexture> _noise;
}

static NSError *wdFailure(NSString *reason) {
    return [NSError errorWithDomain:@"WarpDrive" code:1
                          userInfo:@{NSLocalizedDescriptionKey: reason}];
}

- (instancetype)initWithResources:(NSURL *)directory error:(NSError **)error {
    self = [super init];
    if (!self) return nil;
    _device = MTLCreateSystemDefaultDevice();
    _queue = [_device newCommandQueue];
    if (!_queue) {
        *error = wdFailure(@"Metal is unavailable");
        return nil;
    }
    NSString *text = [NSString stringWithContentsOfURL:[directory URLByAppendingPathComponent:@"Flight.metal"]
                                            encoding:NSUTF8StringEncoding error:error];
    if (!text) return nil;
    id<MTLLibrary> lib = [_device newLibraryWithSource:text options:nil error:error];
    if (!lib) return nil;

    MTLRenderPipelineDescriptor *p = [MTLRenderPipelineDescriptor new];
    p.colorAttachments[0].pixelFormat = MTLPixelFormatBGRA8Unorm;
    p.vertexFunction = [lib newFunctionWithName:@"skyVertex"];
    p.fragmentFunction = [lib newFunctionWithName:@"skyFragment"];
    _sky = [_device newRenderPipelineStateWithDescriptor:p error:error];
    if (!_sky) return nil;

    p.vertexFunction = [lib newFunctionWithName:@"starVertex"];
    p.fragmentFunction = [lib newFunctionWithName:@"starFragment"];
    p.colorAttachments[0].blendingEnabled = YES;
    p.colorAttachments[0].sourceRGBBlendFactor = MTLBlendFactorOne;
    p.colorAttachments[0].destinationRGBBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
    p.colorAttachments[0].sourceAlphaBlendFactor = MTLBlendFactorOne;
    p.colorAttachments[0].destinationAlphaBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
    _stars = [_device newRenderPipelineStateWithDescriptor:p error:error];
    if (!_stars) return nil;

    NSData *data = [NSData dataWithContentsOfURL:[directory URLByAppendingPathComponent:@"Horizon.lut"]
                                         options:NSDataReadingMappedIfSafe error:error];
    if (!data) return nil;
    if (data.length != 384*97*60*4) {
        *error = wdFailure(@"Unexpected horizon profile size");
        return nil;
    }
    MTLTextureDescriptor *h = [MTLTextureDescriptor new];
    h.textureType = MTLTextureType3D;
    h.width = 384; h.height = 97; h.depth = 60;
    h.pixelFormat = MTLPixelFormatRGBA8Unorm;
    h.usage = MTLTextureUsageShaderRead;
    _horizon = [_device newTextureWithDescriptor:h];
    [_horizon replaceRegion:MTLRegionMake3D(0, 0, 0, 384, 97, 60) mipmapLevel:0 slice:0
                  withBytes:data.bytes bytesPerRow:384*4 bytesPerImage:384*97*4];

    // Shared, tileable random field for the octave samples in the gas layer.
    MTLTextureDescriptor *n = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRG8Unorm
                                                                               width:256 height:256 mipmapped:NO];
    n.usage = MTLTextureUsageShaderRead;
    _noise = [_device newTextureWithDescriptor:n];
    if (!_noise || !_horizon) {
        *error = wdFailure(@"Could not create field textures");
        return nil;
    }
    uint32_t rng = 2987123;
    uint8_t field[256*256*2];
    for (size_t i = 0; i < sizeof field; i++) {
        rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5;
        field[i] = rng >> 24;
    }
    [_noise replaceRegion:MTLRegionMake2D(0, 0, 256, 256) mipmapLevel:0 withBytes:field bytesPerRow:256*2];
    return self;
}

- (id<MTLCommandBuffer>)encodeInto:(id<MTLTexture>)texture atSeconds:(double)seconds
                          drawable:(id<CAMetalDrawable>)drawable {
    id<MTLCommandBuffer> cmd = [_queue commandBuffer];
    MTLRenderPassDescriptor *pass = [MTLRenderPassDescriptor renderPassDescriptor];
    pass.colorAttachments[0].texture = texture;
    pass.colorAttachments[0].loadAction = MTLLoadActionDontCare;
    pass.colorAttachments[0].storeAction = MTLStoreActionStore;
    id<MTLRenderCommandEncoder> enc = [cmd renderCommandEncoderWithDescriptor:pass];
    if (!enc) return nil;
    // Keep fast motion in a short floating-point interval. An independent
    // epoch extends the particle sequence without a visible time reset.
    vector_float4 view = {texture.width, texture.height, fmod(seconds, 64.), floor(seconds/64.)};
    [enc setVertexBytes:&view length:sizeof(view) atIndex:0];
    [enc setFragmentBytes:&view length:sizeof(view) atIndex:0];
    [enc setFragmentTexture:_horizon atIndex:0];
    [enc setFragmentTexture:_noise atIndex:1];
    [enc setRenderPipelineState:_sky];
    [enc drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:3];
    [enc setRenderPipelineState:_stars];
    [enc drawPrimitives:MTLPrimitiveTypeTriangleStrip vertexStart:0 vertexCount:4 instanceCount:2400];
    [enc endEncoding];
    if (drawable) [cmd presentDrawable:drawable];
    return cmd;
}
@end
