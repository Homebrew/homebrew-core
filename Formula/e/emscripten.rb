class Emscripten < Formula
  desc "LLVM bytecode to JavaScript compiler"
  homepage "https://emscripten.org/"
  url "https://github.com/emscripten-core/emscripten/archive/refs/tags/7.0.2.tar.gz"
  sha256 "52bd4a7334168d6a9414960a87f712d65e15a228769606c4dc804615c4325249"
  license all_of: [
    "Apache-2.0", # binaryen
    "Apache-2.0" => { with: "LLVM-exception" }, # llvm
    any_of: ["MIT", "NCSA"], # emscripten
  ]
  head "https://github.com/emscripten-core/emscripten.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "8c226858b9617a1871e5dac3bc77bcbd93ff2d3001f38f5b2088d9e1d8cee9be"
    sha256 cellar: :any, arm64_golden_gate: "d95cf871272cd696abcc40ff1c4d1e0f8a6c6c2c5d86e5ce293e01b4ea742a4a"
    sha256 cellar: :any, arm64_tahoe:       "1dc32601f36ec9e04d3c397cf111c83bd526c9a75f3952c729a63685111755c4"
    sha256 cellar: :any, arm64_sequoia:     "21cbaeb8da35cdcdd8fa850efe94422033b330292166233caa4616a1f3d3bf13"
    sha256 cellar: :any, arm64_linux:       "fe358f2dfa075e4312e17f8430fec5649c2cc19b72b08c770e739e6f045c4256"
    sha256 cellar: :any, x86_64_linux:      "5a8911af85026127baaa97a21a97a23665a650779bea3c50f8fc5626b5ff9103"
  end

  depends_on "cmake" => :build
  depends_on "node"
  depends_on "openjdk"
  depends_on "python@3.15"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Use emscripten's recommended binaryen revision to avoid build failures.
  # https://github.com/emscripten-core/emscripten/issues/12252
  # To find the correct binaryen revision, find the corresponding version commit at:
  # https://github.com/emscripten-core/emsdk/blob/main/emscripten-releases-tags.json
  # Then take this commit and go to:
  # https://chromium.googlesource.com/emscripten-releases/+/<commit>/DEPS
  # Then use the listed binaryen_revision for the revision below.
  resource "binaryen" do
    url "https://github.com/WebAssembly/binaryen/archive/33cc6e97e5e5af2e60536f7191d0cea41411917c.tar.gz"
    version "33cc6e97e5e5af2e60536f7191d0cea41411917c"
    sha256 "a364113610abccc28da3d32546812858aa0cd1399191e949e1be058c95d7b4e7"

    livecheck do
      url "https://raw.githubusercontent.com/emscripten-core/emsdk/refs/tags/#{LATEST_VERSION}/emscripten-releases-tags.json"
      regex(/["']binaryen_revision["']:\s*["'](\h+)["']/i)
      strategy :json do |json, regex|
        # TODO: Find a way to replace `json.dig("aliases", "latest")` with substituted LATEST_VERSION
        release_hash = json.dig("releases", json.dig("aliases", "latest"))
        next if release_hash.blank?

        release_url = "https://chromium.googlesource.com/emscripten-releases/+/#{release_hash}/DEPS?format=TEXT"
        match = Homebrew::Livecheck::Strategy.page_content(release_url)[:content].unpack1("m").match(regex)
        next if match.blank?

        match[1]
      end
    end
  end

  # emscripten does not support using the stable version of LLVM.
  # https://github.com/emscripten-core/emscripten/issues/11362
  # See binaryen resource above for instructions on how to update this.
  # Then use the listed llvm_project_revision for the tarball below.
  resource "llvm" do
    url "https://github.com/llvm/llvm-project/archive/fb48f35ece1e70ab2bdfac1e6273fafabefda2bf.tar.gz"
    version "fb48f35ece1e70ab2bdfac1e6273fafabefda2bf"
    sha256 "734eb52b917a06aaabaec23b28a2d4912c58b2dd221c9720d6e557ee783ab8d1"

    livecheck do
      url "https://raw.githubusercontent.com/emscripten-core/emsdk/refs/tags/#{LATEST_VERSION}/emscripten-releases-tags.json"
      regex(/["']llvm_project_revision["']:\s*["'](\h+)["']/i)
      strategy :json do |json, regex|
        # TODO: Find a way to replace `json.dig("aliases", "latest")` with substituted LATEST_VERSION
        release_hash = json.dig("releases", json.dig("aliases", "latest"))
        next if release_hash.blank?

        release_url = "https://chromium.googlesource.com/emscripten-releases/+/#{release_hash}/DEPS?format=TEXT"
        match = Homebrew::Livecheck::Strategy.page_content(release_url)[:content].unpack1("m").match(regex)
        next if match.blank?

        match[1]
      end
    end
  end

  # Expect binaryen 134 from the pinned revision to avoid the version-check warning
  patch do
    url "https://github.com/emscripten-core/emscripten/commit/c463efd9a832f249cae0d8a585014431e19146f1.patch?full_index=1"
    sha256 "e2dd40ad6d6097938dd6c40fd3ac5f5b2f033cb3f2a3e1f9541c701ad2dac8f3"
    type :backport
    resolves "https://github.com/emscripten-core/emscripten/issues/28568"
  end

  deny_network_access!

  def fetch
    system "npm", "ci", *std_npm_args(prefix: false)
  end

  def install
    # Avoid trying to add git hooks or test/third_party submodules which are unneeded
    ENV["CI"] = "1"
    (buildpath/"out").mkpath
    (buildpath/"out/git_submodules.stamp").write "Timestamp file created by Homebrew"

    # https://github.com/emscripten-core/emscripten/blob/main/docs/packaging.md
    system "./bootstrap.py", "--verbose"
    system "./tools/install.py", "--verbose", libexec

    # emscripten needs an llvm build with the following executables:
    # https://github.com/emscripten-core/emscripten/blob/#{version}/docs/packaging.md#dependencies
    resource("llvm").stage do
      projects = %w[
        clang
        lld
      ]

      targets = %w[
        host
        WebAssembly
      ]

      # See upstream configuration in `src/build.py` at
      # https://chromium.googlesource.com/emscripten-releases/
      enable_terminfo = !OS.linux?
      args = %W[
        -DLLVM_ENABLE_LIBXML2=OFF
        -DLLVM_INCLUDE_EXAMPLES=OFF
        -DLLVM_LINK_LLVM_DYLIB=OFF
        -DLLVM_BUILD_LLVM_DYLIB=OFF
        -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON
        -DLLVM_ENABLE_BINDINGS=OFF
        -DLLVM_TOOL_LTO_BUILD=OFF
        -DLLVM_INSTALL_TOOLCHAIN_ONLY=ON
        -DLLVM_TARGETS_TO_BUILD=#{targets.join(";")}
        -DLLVM_ENABLE_PROJECTS=#{projects.join(";")}
        -DLLVM_ENABLE_TERMINFO=#{enable_terminfo}
        -DCLANG_ENABLE_ARCMT=OFF
        -DCLANG_ENABLE_STATIC_ANALYZER=OFF
        -DLLVM_INCLUDE_TESTS=OFF
        -DLLVM_INSTALL_UTILS=OFF
        -DLLVM_ENABLE_ZSTD=OFF
        -DLLVM_ENABLE_LZMA=OFF
        -DLLVM_ENABLE_Z3_SOLVER=OFF
        -DLLVM_INCLUDE_BENCHMARKS=OFF
      ]
      args << "-DLLVM_ENABLE_LIBEDIT=OFF" if OS.linux?

      system "cmake", "-S", "llvm", "-B", "build",
                      "-G", "Unix Makefiles",
                      *args, *std_cmake_args(install_prefix: libexec/"llvm")
      system "cmake", "--build", "build"
      system "cmake", "--build", "build", "--target", "install"

      # Remove unneeded tools. Taken from upstream `src/build.py`.
      unneeded = %w[
        check cl cpp extef-mapping format func-mapping import-test offload-bundler refactor rename
      ].map { |suffix| "clang-#{suffix}" }
      unneeded += %w[lld-link ld.lld ld64.lld llvm-lib ld64.lld.darwinnew ld64.lld.darwinold]
      (libexec/"llvm/bin").glob("{#{unneeded.join(",")}}").map(&:unlink)
      (libexec/"llvm/lib").glob("libclang.{dylib,so.*}").map(&:unlink)

      # Include needed tools omitted by `LLVM_INSTALL_TOOLCHAIN_ONLY`.
      # Taken from upstream `src/build.py`.
      extra_tools = %w[FileCheck llc llvm-as llvm-dis llvm-link llvm-mc
                       llvm-nm llvm-objdump llvm-readobj llvm-size opt
                       llvm-dwarfdump llvm-dwp]
      (libexec/"llvm/bin").install extra_tools.map { |tool| "build/bin/#{tool}" }

      %w[clang clang++].each do |compiler|
        (libexec/"llvm/bin").install_symlink compiler => "wasm32-#{compiler}"
        (libexec/"llvm/bin").install_symlink compiler => "wasm32-wasi-#{compiler}"
        bin.install_symlink libexec/"llvm/bin/wasm32-#{compiler}"
        bin.install_symlink libexec/"llvm/bin/wasm32-wasi-#{compiler}"
      end
    end

    resource("binaryen").stage do
      system "cmake", "-S", ".", "-B", "build",
                      "-DBUILD_TESTS=OFF",
                      *std_cmake_args(install_prefix: libexec/"binaryen")
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end

    # Delete prebuilt GraalVM image
    if OS.linux? && Hardware::CPU.intel?
      rm_r(libexec/"node_modules/google-closure-compiler-linux")
    elsif OS.linux? && Hardware::CPU.arm64?
      rm_r(libexec/"node_modules/google-closure-compiler-linux-arm64")
    elsif OS.mac? && Hardware::CPU.arm?
      rm_r(libexec/"node_modules/google-closure-compiler-macos")
    end

    # Avoid hardcoding the executables we pass to `env_script_all_files` below.
    # Exclude executables with `.py` extensions as the only one without an
    # entry point script is bootstrap.py which should not be exposed.
    emscripts = libexec.children.select do |pn|
      pn.file? && pn.executable? && pn.extname != ".py"
    end

    # Add JAVA_HOME to env_script so that google-closure-compiler can find OpenJDK
    bin.install emscripts
    bin.env_script_all_files libexec, Language::Java.overridable_java_home_env.merge(EMSDK_PYTHON: python3)

    (libexec/"post-install").write <<~SH
      #!/bin/sh
      set -e
      config="#{opt_libexec}/.emscripten"
      [ -e "$config" ] && exit 0
      if [ -e "$HOME/.emscripten" ]; then
        echo "Skipping configuration generation"
        echo "You have a ~/.emscripten configuration file. Remove it and run brew postinstall emscripten"
        exit 0
      fi
      "#{opt_bin}/emcc" --generate-config
      sed -E -i.bak \
        -e "s|^LLVM_ROOT[[:space:]]*[?+:!]?=.*$|LLVM_ROOT='#{opt_libexec}/llvm/bin'|" \
        -e "s|^BINARYEN_ROOT[[:space:]]*[?+:!]?=.*$|BINARYEN_ROOT='#{opt_libexec}/binaryen'|" \
        -e "s|^NODE_JS[[:space:]]*[?+:!]?=.*$|NODE_JS='#{formula_opt_bin("node")}/node'|" \
        "$config"
      rm -f "$config.bak"
    SH
    chmod 0755, libexec/"post-install"
  end

  post_install_steps do
    run "post-install", base: :libexec
  end

  test do
    ENV["EM_CACHE"] = testpath

    # We're targeting WASM, so we don't want to use the macOS SDK here.
    ENV.remove_macosxsdk if OS.mac?
    # Avoid errors on Linux when other formulae like `sdl12-compat` are installed
    ENV.delete "CPATH"

    (testpath/"test.c").write <<~C
      #include <stdio.h>
      int main()
      {
        printf("Hello World!");
        return 0;
      }
    C

    system bin/"emcc", "test.c", "-o", "test.js", "-s", "NO_EXIT_RUNTIME=0", "-O2", "-Werror=version-check"
    assert_equal "Hello World!", shell_output("node test.js").chomp
  end
end
