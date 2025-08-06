import os
import gradio as gr
from iopaint.api import Api
from iopaint.schema import ApiConfig, Device

# 配置
config = ApiConfig(
    host="0.0.0.0",
    port=7860,
    model="lama",
    device=Device.cpu,
    enable_interactive_seg=True,
    enable_remove_bg=True,
)

# 创建Gradio界面
def create_gradio_interface():
    with gr.Blocks(title="IOPaint - AI Image Inpainting") as demo:
        gr.Markdown("# 🎨 IOPaint - AI Image Inpainting Tool")
        
        with gr.Row():
            with gr.Column():
                input_image = gr.Image(label="Input Image", type="pil")
                mask_image = gr.Image(label="Mask (Optional)", type="pil")
                
                with gr.Row():
                    model_select = gr.Dropdown(
                        choices=["lama", "anime-lama", "ldm", "zits"],
                        value="lama",
                        label="Model"
                    )
                    device_select = gr.Dropdown(
                        choices=["cpu", "cuda"],
                        value="cpu",
                        label="Device"
                    )
                
                process_btn = gr.Button("Process Image", variant="primary")
            
            with gr.Column():
                output_image = gr.Image(label="Output Image", type="pil")
        
        def process_image(image, mask, model, device):
            if image is None:
                return None
            
            # 这里调用IOPaint的API
            # 实际实现需要集成到Gradio界面中
            return image  # 临时返回原图
        
        process_btn.click(
            fn=process_image,
            inputs=[input_image, mask_image, model_select, device_select],
            outputs=output_image
        )
    
    return demo

# 启动应用
if __name__ == "__main__":
    demo = create_gradio_interface()
    demo.launch(server_name="0.0.0.0", server_port=7860) 