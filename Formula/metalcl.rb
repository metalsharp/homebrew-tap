class Metalcl < Formula
  desc "OpenCL 3.1 on Metal for Apple silicon Macs"
  homepage "https://github.com/metalsharp/MetalCL"
  url "https://github.com/metalsharp/MetalCL/releases/download/v1.0.2/metalcl-1.0.2-macos.tar.gz"
  sha256 "d16ffa4546bb34b152420d8fb4e8fad4dcd2eb9c86fc1bf5fa3ae4e4a47cd29b"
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
