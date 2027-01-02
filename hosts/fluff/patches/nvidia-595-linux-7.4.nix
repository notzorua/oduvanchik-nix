driver:

driver.overrideAttrs (old: {
  postPatch = (old.postPatch or "") + ''
    echo "Applying NVIDIA Linux 7.4 compatibility patch v2"

    uvm=$(find . -type f -path '*/nvidia-uvm/uvm_hmm.c' -print -quit)
    drm=$(find . -type f -path '*/nvidia-drm/nvidia-drm-drv.c' -print -quit)

    test -n "$uvm"
    test -n "$drm"

    echo "Patching UVM memory management"

    substituteInPlace "$uvm" \
      --replace-fail \
        'is_vm_hugetlb_page(vma)' \
        'vma_is_hugetlb(vma)' \
      --replace-fail \
        '(vma->vm_flags & VM_SPECIAL)' \
        '(vma->vm_flags & (VM_IO | VM_DONTEXPAND | VM_PFNMAP | VM_MIXEDMAP))'

    echo "Patching DRM framebuffer header"

    substituteInPlace "$drm" \
      --replace-fail \
        'drm/drm_fb_helper.h' \
        'drm/clients/drm_fbdev_helper.h'

    echo "Compatibility patch v2 applied"
  '';
})
