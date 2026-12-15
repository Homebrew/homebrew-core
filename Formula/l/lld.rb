class Lld < Formula
  desc "LLVM Project Linker"
  homepage "https://lld.llvm.org/"
  url "https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.7/llvm-project-23.1.7.src.tar.xz"
  sha256 "dad1251bcc0b96000c6dc68097b571b7de9794cb77c30c0adbd35d297de6923c"
  license "Apache-2.0" => { with: "LLVM-exception" }
  compatibility_version 2
  head "https://github.com/llvm/llvm-project.git", branch: "main"

  livecheck do
    formula "llvm"
  end

  bottle do
    manifest_sha256 "5d18d3d94cc6bd7becfeee47f285ff288d14170781a83b37c736358d019400ec"
    sha256 cellar: :any, arm64_golden_gate: "c94ec247585904a896acf825fcc12bf58a22f0f628a8af0680c01a9fd1dfeeec"
    sha256 cellar: :any, arm64_tahoe:       "e4ea9414f5016fa815661cdedc81f248c53718342842f41f32ae64cf47fcce9d"
    sha256 cellar: :any, arm64_sequoia:     "e3583b85234f2f099ca2664ed32b45cecb90babd4de86d9512aced43b3ac0d91"
    sha256 cellar: :any, arm64_linux:       "fccf24023fc79fb7272311e7456235b43aa11d3447b9d64cdbe41707cfe48b9c"
    sha256 cellar: :any, x86_64_linux:      "76e12aaeb885aa4c3640a07826cfa62084c09ad48d3315dcd5963f443014e9f6"
  end

  depends_on "cmake" => :build
  depends_on "llvm"
  depends_on "zstd"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # These used to be part of LLVM.
  link_overwrite "bin/lld", "bin/ld64.lld", "bin/ld.lld", "bin/lld-link", "bin/wasm-ld"
  link_overwrite "include/lld/*", "lib/cmake/lld/*"

  deny_network_access!

  def install
    system "cmake", "-S", "lld", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DLLD_VENDOR=#{tap&.user}",
                    "-DLLVM_ENABLE_LTO=ON",
                    "-DLLVM_INCLUDE_TESTS=OFF",
                    "-DLLVM_USE_SYMLINKS=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    man1.install Utils::Gzip.compress("lld/docs/ld.lld.1")
  end

  test do
    assert_match version.major_minor_patch.to_s, shell_output("#{bin}/wasm-ld --version")

    (testpath/"bin/lld").write <<~BASH
      #!/bin/bash
      exit 1
    BASH
    chmod "+x", "bin/lld"

    (testpath/"bin").install_symlink "lld" => "ld64.lld"
    (testpath/"bin").install_symlink "lld" => "ld.lld"

    (testpath/"test.c").write <<~C
      #include <stdio.h>
      int main() {
        printf("hello, world!");
        return 0;
      }
    C

    error_message = case ENV.compiler
    when /^gcc(-\d+)?$/ then "ld returned 1 exit status"
    when :clang then "linker command failed"
    else odie "unexpected compiler"
    end

    # Check that the `-fuse-ld=lld` flag actually picks up LLD from PATH.
    with_env(PATH: "#{testpath}/bin:#{ENV["PATH"]}") do
      assert_match error_message, shell_output("#{ENV.cc} -v -fuse-ld=lld test.c 2>&1", 1)
    end

    system ENV.cc, "-v", "-fuse-ld=lld", "test.c", "-o", "test"
    assert_match "hello, world!", shell_output("./test")
  end
end
