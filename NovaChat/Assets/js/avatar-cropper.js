(function () {
    let img = null;
    let scale = 1;
    let minScale = 1;
    let rotation = 0; // degrees: 0, 90, 180, 270
    let offsetX = 0;
    let offsetY = 0;
    let dragging = false;
    let startX = 0;
    let startY = 0;
    let bsModal = null;

    const VIEW_SIZE = 320;
    const CIRCLE_RADIUS = 135;
    const EXPORT_SIZE = 400;

    function $(id) { return document.getElementById(id); }

    function initModal() {
        const modalEl = $("tgAvatarModal");
        if (!modalEl) return;
        if (!bsModal && window.bootstrap) {
            bsModal = new bootstrap.Modal(modalEl);
        }
    }

    function openFile(file) {
        if (!file) return;
        const okTypes = ["image/jpeg", "image/png", "image/webp"];
        if (!okTypes.includes(file.type)) {
            alert("Chỉ hỗ trợ ảnh JPG, PNG hoặc WEBP.");
            return;
        }
        if (file.size > 8 * 1024 * 1024) {
            alert("Ảnh gốc quá lớn (tối đa 8 MB).");
            return;
        }

        const reader = new FileReader();
        reader.onload = function (e) {
            const loaded = new Image();
            loaded.onload = function () {
                img = loaded;
                rotation = 0;
                const diameter = CIRCLE_RADIUS * 2;
                minScale = Math.max(diameter / img.width, diameter / img.height);
                scale = minScale;
                offsetX = 0;
                offsetY = 0;

                const slider = $("tgZoomRange");
                if (slider) {
                    slider.min = minScale.toFixed(3);
                    slider.max = (minScale * 3.5).toFixed(3);
                    slider.step = (minScale * 0.02).toFixed(4);
                    slider.value = scale;
                }

                initModal();
                if (bsModal) bsModal.show();
                setTimeout(draw, 80);
            };
            loaded.src = e.target.result;
        };
        reader.readAsDataURL(file);
    }

    function draw() {
        const canvas = $("tgCropCanvas");
        if (!canvas || !img) return;
        const ctx = canvas.getContext("2d");
        ctx.clearRect(0, 0, VIEW_SIZE, VIEW_SIZE);

        // Background
        ctx.fillStyle = "#0b1623";
        ctx.fillRect(0, 0, VIEW_SIZE, VIEW_SIZE);

        // Draw transformed image
        ctx.save();
        ctx.translate(VIEW_SIZE / 2 + offsetX, VIEW_SIZE / 2 + offsetY);
        ctx.rotate((rotation * Math.PI) / 180);
        ctx.scale(scale, scale);
        ctx.drawImage(img, -img.width / 2, -img.height / 2);
        ctx.restore();

        // Telegram-style dark mask with circular cutout
        ctx.save();
        ctx.fillStyle = "rgba(11, 22, 35, 0.62)";
        ctx.beginPath();
        ctx.rect(0, 0, VIEW_SIZE, VIEW_SIZE);
        ctx.arc(VIEW_SIZE / 2, VIEW_SIZE / 2, CIRCLE_RADIUS, 0, Math.PI * 2, true);
        ctx.fill();

        // Crisp circular border ring
        ctx.strokeStyle = "rgba(255, 255, 255, 0.85)";
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.arc(VIEW_SIZE / 2, VIEW_SIZE / 2, CIRCLE_RADIUS, 0, Math.PI * 2);
        ctx.stroke();
        ctx.restore();
    }

    function exportCroppedDataUrl() {
        const out = document.createElement("canvas");
        out.width = EXPORT_SIZE;
        out.height = EXPORT_SIZE;
        const ctx = out.getContext("2d");

        const ratio = EXPORT_SIZE / (CIRCLE_RADIUS * 2);
        ctx.fillStyle = "#ffffff";
        ctx.fillRect(0, 0, EXPORT_SIZE, EXPORT_SIZE);

        ctx.save();
        ctx.translate(EXPORT_SIZE / 2 + offsetX * ratio, EXPORT_SIZE / 2 + offsetY * ratio);
        ctx.rotate((rotation * Math.PI) / 180);
        ctx.scale(scale * ratio, scale * ratio);
        ctx.drawImage(img, -img.width / 2, -img.height / 2);
        ctx.restore();

        return out.toDataURL("image/jpeg", 0.9);
    }

    function bindEvents() {
        const canvas = $("tgCropCanvas");
        if (!canvas) return;

        // Pointer drag (mouse + touch)
        canvas.addEventListener("pointerdown", function (e) {
            dragging = true;
            startX = e.clientX - offsetX;
            startY = e.clientY - offsetY;
            canvas.setPointerCapture(e.pointerId);
        });
        canvas.addEventListener("pointermove", function (e) {
            if (!dragging) return;
            offsetX = e.clientX - startX;
            offsetY = e.clientY - startY;
            draw();
        });
        canvas.addEventListener("pointerup", function () { dragging = false; });
        canvas.addEventListener("pointercancel", function () { dragging = false; });

        // Wheel zoom
        canvas.addEventListener("wheel", function (e) {
            e.preventDefault();
            if (!img) return;
            const factor = e.deltaY < 0 ? 1.08 : 0.92;
            const next = Math.min(minScale * 3.5, Math.max(minScale * 0.85, scale * factor));
            scale = next;
            const slider = $("tgZoomRange");
            if (slider) slider.value = scale;
            draw();
        }, { passive: false });

        // Zoom slider
        const slider = $("tgZoomRange");
        if (slider) {
            slider.addEventListener("input", function () {
                scale = parseFloat(this.value) || minScale;
                draw();
            });
        }

        // Rotate 90 deg
        const btnRotate = $("btnTgRotate");
        if (btnRotate) {
            btnRotate.addEventListener("click", function () {
                rotation = (rotation + 90) % 360;
                draw();
            });
        }

        // Confirm & submit cropped avatar immediately
        const btnConfirm = $("btnTgConfirmAvatar");
        if (btnConfirm) {
            btnConfirm.addEventListener("click", function () {
                if (!img) return;
                const dataUrl = exportCroppedDataUrl();
                const hfId = btnConfirm.getAttribute("data-hf-id");
                const postBtnId = btnConfirm.getAttribute("data-postbtn-id");
                const hf = $(hfId);
                const postBtn = $(postBtnId);
                if (hf && postBtn) {
                    hf.value = dataUrl;
                    if (bsModal) bsModal.hide();
                    postBtn.click();
                }
            });
        }

        // Trigger file input from clicking avatar circle
        const picker = $("tgAvatarPicker");
        if (picker) {
            picker.addEventListener("change", function () {
                if (this.files && this.files[0]) {
                    openFile(this.files[0]);
                    this.value = "";
                }
            });
        }

        // Also hook existing FileUpload so picking there opens Telegram cropper too
        const fu = document.querySelector("input[type='file'][id$='fuAvatar']");
        if (fu) {
            fu.addEventListener("change", function () {
                if (this.files && this.files[0]) {
                    openFile(this.files[0]);
                    this.value = "";
                }
            });
        }
    }

    window.TgAvatarCropper = {
        triggerPick: function () {
            const p = $("tgAvatarPicker");
            if (p) p.click();
        }
    };

    document.addEventListener("DOMContentLoaded", bindEvents);
})();
