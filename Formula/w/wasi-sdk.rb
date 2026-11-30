class WasiSdk < Formula
  desc "WASI-enabled WebAssembly C/C++ toolchain"
  homepage "https://github.com/WebAssembly/wasi-sdk"
  url "https://github.com/WebAssembly/wasi-sdk/archive/refs/tags/wasi-sdk-34.tar.gz"
  sha256 "3d7bc84a88b1a90a6cec5a6797e744c958bb7b357781797003a0ca2a8beaa2c9"
  license "Apache-2.0" => { with: "LLVM-exception" }

  livecheck do
    url :stable
    # Skip pre-releases such as `wasi-sdk-34-rc.3`
    regex(/^wasi-sdk[._-]v?(\d+(?:\.\d+)*)$/i)
  end

  depends_on "cmake" => :test
  depends_on "wasmtime" => :test
  depends_on "lld"
  depends_on "llvm"
  depends_on "wasi-libc"
  depends_on "wasi-runtimes"
  depends_on "wasm-component-ld"

  resource "config" do
    # `config.guess` and `config.sub` files that recognise WASI
    # https://github.com/WebAssembly/wasi-sdk/blob/wasi-sdk-34/src/config
    url "https://git.savannah.gnu.org/git/config.git", revision: "f992bcc08219edb283d2ab31dd3871a4a0e8220e"
  end

  def install
    llvm = Formula["llvm"]
    llvm_bin = llvm.opt_bin
    lld_bin = formula_opt_bin("lld")
    wasm_component_ld_bin = formula_opt_bin("wasm-component-ld")

    (libexec/"bin").mkpath

    # Upstream builds `clang` with wasm32-wasi default target. Since Homebrew's
    # Clang can't be reconfigured, this behavior is reproduced via this script.
    # The sysroot and resource directory were installed in Homebrew's
    # `/etc/clang` by `wasi-runtimes`.
    (libexec/"bin/clang").write <<~SH
      #!/bin/bash
      name="${0##*/}"
      tool="clang"
      target="wasm32-wasip1"
      case "$name" in
        wasm32-*-clang++) tool="clang++"; target="${name%-clang++}" ;;
        wasm32-*-clang) target="${name%-clang}" ;;
        clang++|clang-cpp) tool="$name" ;;
      esac
      export PATH="#{lld_bin}:#{wasm_component_ld_bin}:${PATH}"
      exec "#{llvm_bin}/${tool}" --target="${target}" "$@"
    SH
    chmod 0755, libexec/"bin/clang"

    %w[clang++ clang-cpp].each do |name|
      (libexec/"bin").install_symlink "clang" => name if (llvm_bin/name).exist?
    end

    # See targets at: https://github.com/WebAssembly/wasi-sdk/blob/wasi-sdk-34/CMakeLists.txt#L14
    %w[
      wasm32-wasip1
      wasm32-wasip2
      wasm32-wasip3
      wasm32-wasip1-threads
    ].each do |target|
      (libexec/"bin").install_symlink "clang" => "#{target}-clang"
      (libexec/"bin").install_symlink "clang" => "#{target}-clang++"
    end

    %w[
      clang-apply-replacements clang-format clang-scan-deps clang-tidy
      git-clang-format lldb llvm-addr2line llvm-ar llvm-config llvm-cxxfilt
      llvm-dwarfdump llvm-dwp llvm-mc llvm-nm llvm-objcopy llvm-objdump
      llvm-ranlib llvm-size llvm-strings llvm-strip llvm-symbolizer
      run-clang-tidy
    ].each do |tool|
      (libexec/"bin").install_symlink llvm_bin/tool if (llvm_bin/tool).exist?
    end

    {
      "ar"      => "llvm-ar",
      "c++filt" => "llvm-cxxfilt",
      "nm"      => "llvm-nm",
      "objcopy" => "llvm-objcopy",
      "objdump" => "llvm-objdump",
      "ranlib"  => "llvm-ranlib",
      "size"    => "llvm-size",
      "strings" => "llvm-strings",
      "strip"   => "llvm-strip",
    }.each do |name, tool|
      (libexec/"bin").install_symlink llvm_bin/tool => name if (llvm_bin/tool).exist?
    end

    %w[ld.lld ld64.lld lld lld-link wasm-ld].each do |tool|
      (libexec/"bin").install_symlink lld_bin/tool if (lld_bin/tool).exist?
    end
    (libexec/"bin").install_symlink wasm_component_ld_bin/"wasm-component-ld"

    # Use `wasi-runtimes` Clang resource directory
    (libexec/"lib/clang").mkpath
    (libexec/"lib/clang").install_symlink Formula["wasi-runtimes"].opt_pkgshare => llvm.version.major.to_s

    # Include headers and libraries from `wasi-libc` and `wasi-runtimes`
    (libexec/"share").install_symlink HOMEBREW_PREFIX/"share/wasi-sysroot"

    # CMake toolchain files
    (libexec/"share/cmake").install "wasi-sdk-p1.cmake", "wasi-sdk-p2.cmake",
                                "wasi-sdk-p3.cmake", "wasi-sdk-pthread.cmake"
    (libexec/"share/cmake/Platform").install "cmake/Platform/WASI.cmake"

    resource("config").stage do
      (libexec/"share/misc").install "config.guess", "config.sub"
    end

    # https://github.com/WebAssembly/wasi-sdk/blob/wasi-sdk-34/version.py#L120-L125
    config_revision = resource("config").specs[:revision]
    (libexec/"VERSION").write <<~EOS
      #{version}.0
      wasi-libc: #{Formula["wasi-libc"].version}
      llvm: #{llvm.version}
      llvm-version: #{llvm.version}
      config: #{config_revision[0, 12]}
    EOS
  end

  test do
    # We're targeting WASM, so we don't want to use the macOS SDK here.
    ENV.remove_macosxsdk if OS.mac?
    ENV.remove_cc_etc
    # Avoid errors on Linux when other formulae like `sdl12-compat` are installed
    ENV.delete "CPATH"

    (testpath/"hello.c").write <<~C
      #include <stdio.h>
      int main(void) {
        printf("Hello, WASI!");
        return 0;
      }
    C

    (testpath/"hello.cpp").write <<~CPP
      #include <iostream>
      int main() {
        std::cout << "Hello, WASI C++!";
        return 0;
      }
    CPP

    cases = [
      { cmd: [opt_libexec/"bin/clang", "hello.c"], out: "hello-p1.wasm", expect: "Hello, WASI!" },
      {
        cmd:    [opt_libexec/"bin/clang", "--target=wasm32-wasip2", "hello.c"],
        out:    "hello-p2.wasm",
        expect: "Hello, WASI!",
      },
      { cmd: [opt_libexec/"bin/wasm32-wasip2-clang", "hello.c"], out: "hello-p2-named.wasm", expect: "Hello, WASI!" },
      { cmd: [opt_libexec/"bin/clang++", "hello.cpp"], out: "hello-cpp.wasm", expect: "Hello, WASI C++!" },
      {
        cmd:    [opt_libexec/"bin/wasm32-wasip2-clang++", "hello.cpp"],
        out:    "hello-cpp-p2.wasm",
        expect: "Hello, WASI C++!",
      },
    ]
    cases.each do |c|
      system(*c[:cmd], "-o", c[:out])
      assert_equal c[:expect], shell_output("wasmtime run #{testpath}/#{c[:out]}").chomp
    end

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.26)
      project(hello C)
      add_executable(hello hello.c)
      # https://github.com/WebAssembly/wasi-sdk/issues/669
      set_target_properties(hello PROPERTIES
        OUTPUT_NAME hello
        SUFFIX .wasm
      )
    CMAKE
    system "cmake", "-S", testpath, "-B", testpath/"build",
                  "-DCMAKE_TOOLCHAIN_FILE=#{opt_libexec}/share/cmake/wasi-sdk-p2.cmake"
    system "cmake", "--build", testpath/"build"
    assert_equal "Hello, WASI!", shell_output("wasmtime run #{testpath}/build/hello.wasm").chomp
  end
end
