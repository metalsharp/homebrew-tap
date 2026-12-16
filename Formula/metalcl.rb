class Metalcl < Formula
  desc "OpenCL 3.1 on Metal for Apple silicon Macs"
  homepage "https://github.com/metalsharp/MetalCL"
  url "https://github.com/metalsharp/MetalCL/releases/download/v1.1.0/metalcl-1.1.0-macos.tar.gz"
  sha256 "8994a1eeb2a0b2026c2c6dc50fe9b43a2a3f88f4a4458e09aedd5d9a8b1df755"
  license "LGPL-3.0-or-later"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    libexec.install Dir["*"]
    (bin/"metalcl-run").write_env_script libexec/"bin/metalcl-run", METALCL_ROOT: opt_libexec
    lib.install_symlink Dir[libexec/"lib/*.dylib"]
  end

  def caveats
    <<~EOS
      To run a program with MetalCL in place of Apple's OpenCL:
        metalcl-run PROGRAM

      To link a program to it, use:
        -I#{opt_libexec}/include -L#{opt_lib} -lMetalCL
    EOS
  end

  test do
    (testpath/"test.c").write <<~C
      #include <CL/cl.h>
      #include <stdio.h>
      int main(void) {
        cl_platform_id p;
        char version[64];
        if (clGetPlatformIDs(1, &p, NULL) || clGetPlatformInfo(p, CL_PLATFORM_VERSION, sizeof version, version, NULL)) return 1;
        puts(version);
        return 0;
      }
    C
    system ENV.cc, "-DCL_TARGET_OPENCL_VERSION=300", "-I#{libexec}/include", "test.c",
           "-L#{lib}", "-lMetalCL", "-o", "test"
    assert_match "MetalCL", shell_output("./test")
  end
end
