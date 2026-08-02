import SwiftUI
import MetalKit

struct MetalDistortionView: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> MTKView {
        let mtkView = MTKView()
        mtkView.device = MTLCreateSystemDefaultDevice()
        mtkView.framebufferOnly = false
        mtkView.isPaused = false
        mtkView.enableSetNeedsDisplay = false
        mtkView.backgroundColor = UIColor.clear
        mtkView.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        context.coordinator.configure(view: mtkView)
        return mtkView
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        // nothing dynamic to update from SwiftUI state (animation is internal)
    }

    class Coordinator: NSObject, MTKViewDelegate {
        var device: MTLDevice!
        var queue: MTLCommandQueue!
        var pipeline: MTLRenderPipelineState!
        var library: MTLLibrary!
        var time: Float = 0
        var noiseTexture: MTLTexture?
        weak var view: MTKView?
        var displayLink: CADisplayLink?

        func configure(view: MTKView) {
            self.view = view
            guard let device = view.device else { return }
            self.device = device
            self.queue = device.makeCommandQueue()
            // Load default library from the app bundle (contains GlassDistortion.metal compiled into it)
            self.library = try? device.makeDefaultLibrary(bundle: .main)

            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            descriptor.vertexFunction = library.makeFunction(name: "passthroughVertex")
            descriptor.fragmentFunction = library.makeFunction(name: "glassFragment")
            self.pipeline = try? device.makeRenderPipelineState(descriptor: descriptor)

            // Load noise from asset
            if let url = Bundle.main.url(forResource: "noiseTexture", withExtension: "png"),
               let data = try? Data(contentsOf: url) {
                let loader = MTKTextureLoader(device: device)
                self.noiseTexture = try? loader.newTexture(data: data, options: [
                    MTKTextureLoader.Option.SRGB : false
                ])
            }

            view.delegate = self
            startDisplayLink()
        }

        func startDisplayLink() {
            stopDisplayLink()
            let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60)
            link.add(to: .main, forMode: .common)
            displayLink = link
        }
        func stopDisplayLink() {
            displayLink?.invalidate()
            displayLink = nil
        }

        @objc func tick(_ link: CADisplayLink) {
            time += Float(link.duration)
            view?.draw()
        }

        // MARK: - MTKViewDelegate
        func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

        func draw(in view: MTKView) {
            guard let drawable = view.currentDrawable,
                  let desc = view.currentRenderPassDescriptor,
                  let cmd = queue.makeCommandBuffer(),
                  let enc = cmd.makeRenderCommandEncoder(descriptor: desc)
            else { return }

            enc.setRenderPipelineState(pipeline)

            // Set time for animation
            var t = time
            enc.setFragmentBytes(&t, length: MemoryLayout<Float>.size, index: 0)

            // Bind noise texture
            if let tex = noiseTexture { enc.setFragmentTexture(tex, index: 1) }

            // Fullscreen triangle (no vertex buffer needed in this pipeline)
            enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
            enc.endEncoding()

            cmd.present(drawable)
            cmd.commit()
        }
    }
}