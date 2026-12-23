class SlintCpp < Formula
  desc "C++ library and headers for the Slint UI toolkit"
  homepage "https://slint.dev/"
  url "https://github.com/slint-ui/slint/archive/refs/tags/v1.19.1.tar.gz"
  sha256 "9c921f375de12fcf8647ddf076cf13af579b5cff61db5800e378cbedea9bff19"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "de684cc7b6926fff1dbb017c23908befc81ccdeedb456fb2f8070157d993afb5"
    sha256 cellar: :any, arm64_golden_gate: "4771d6433dcec7df724d75c55599a1d68d6b4d99547eb5ad96fb7480263eb82f"
    sha256 cellar: :any, arm64_tahoe:       "71ca56a265260ce1f7c45db3806567d56b2e8fef588b0726808a09e9a4366281"
    sha256 cellar: :any, arm64_sequoia:     "309b04c96547842792d4efcc067abf65d2c5c19427776148df5925169fb4bd10"
    sha256 cellar: :any, arm64_linux:       "61c4f0ff229eae8e867a883d07dbaac77bf8295bfa53f319a0c37a6fd1a9d50a"
    sha256 cellar: :any, x86_64_linux:      "47799cd08ebe9d44e374db82b6e09ad5dd27e9677a8a9e792b2ba53a321453ae"
  end

  head do
    url "https://github.com/slint-ui/slint.git", branch: "master"

    resource "rust-skia" do
      url "https://github.com/rust-skia/rust-skia.git", branch: "master"
    end
  end

  depends_on "cmake" => :build
  depends_on "corrosion" => :build
  depends_on "ninja" => :build
  depends_on "rust" => :build

  uses_from_macos "llvm" => :build
  uses_from_macos "python" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "expat"
    depends_on "fontconfig"
    depends_on "freetype"
    depends_on "harfbuzz"
    depends_on "icu4c@79"
    depends_on "jpeg-turbo"
    depends_on "libpng"
    depends_on "zlib-ng-compat"
  end

  fails_with :gcc do
    cause "Skia build uses clang target option"
  end

  resource "skia" do
    url "https://github.com/rust-skia/skia/archive/refs/tags/m157.2.tar.gz"
    sha256 "94cf39b0fcc606b42c3e25608b221b045ae0370c568df0c7fbc5dd773c4630a1"

    livecheck do
      url "https://raw.githubusercontent.com/slint-ui/slint/refs/tags/v#{LATEST_VERSION}/Cargo.lock"
      regex(/^skia = "m(\d+(?:\.\d+)+)"$/i)
      strategy :page_match do |page, regex|
        bindings_version = page[/name = "skia-bindings"\s*version = "(\d+(?:\.\d+)+)"/i, 1]
        next unless bindings_version

        url = "https://raw.githubusercontent.com/rust-skia/rust-skia/" \
              "refs/tags/#{bindings_version}/skia-bindings/Cargo.toml"
        Homebrew::Livecheck::Strategy.page_content(url)[:content]&.[](regex, 1)
      end
    end
  end

  resource "gn" do
    url "https://gn.googlesource.com/gn.git",
        revision: "b2afae122eeb6ce09c52d63f67dc53fc517dbdc8"
    version "b2afae122eeb6ce09c52d63f67dc53fc517dbdc8"

    livecheck do
      url "https://raw.githubusercontent.com/slint-ui/slint/refs/tags/v#{LATEST_VERSION}/Cargo.lock"
      regex(/^\s*rev = ["'](\h+)["']$/i)
      strategy :page_match do |page, regex|
        bindings_version = page[/name = "skia-bindings"\s*version = "(\d+(?:\.\d+)+)"/i, 1]
        next unless bindings_version

        bindings_url = "https://raw.githubusercontent.com/rust-skia/rust-skia/" \
                       "refs/tags/#{bindings_version}/skia-bindings/Cargo.toml"
        bindings_manifest = Homebrew::Livecheck::Strategy.page_content(bindings_url)[:content]
        skia_version = bindings_manifest&.[](/^skia = "m(\d+(?:\.\d+)+)"$/i, 1)
        next unless skia_version

        url = "https://raw.githubusercontent.com/rust-skia/skia/refs/tags/m#{skia_version}/bin/fetch-gn"
        Homebrew::Livecheck::Strategy.page_content(url)[:content]&.[](regex, 1)
      end
    end
  end

  deny_network_access!

  def fetch
    # On HEAD, prefer skia resource if compatible but switch to rust-skia submodule if newer version is needed
    skia_bindings_version = File.read("Cargo.lock")[/name = "skia-bindings"\s*version = "(\d+(?:\.\d+)+)"/i, 1]
    if build.head? && resource("skia").version.major != Version.new(skia_bindings_version).minor
      resource("rust-skia").stage do
        system "git", "checkout", "--force", "--recurse-submodules", "refs/tags/#{skia_bindings_version}"
        buildpath.install "skia-bindings/skia"
      end
    else
      resource("skia").stage("skia")
    end

    ENV["GIT_SYNC_DEPS_SKIP_EMSDK"] = "1"
    ENV["GIT_SYNC_DEPS_SKIP_FETCH_GN"] = "1"

    system "python3", "skia/tools/git-sync-deps"
    system "cargo", "fetch", "--locked" # cbindgen needs all targets
  end

  def install
    resource("gn").stage do
      system "python3", "build/gen.py"
      system "ninja", "-C", "out", "gn"
      buildpath.install "out/gn"
    end

    ENV["FORCE_SKIA_BUILD"] = "1" # avoid pre-built `skia`
    ENV["SKIA_GN_COMMAND"] = buildpath/"gn"
    ENV["SKIA_SOURCE_DIR"] = buildpath/"skia"
    # On macOS, `skia-bindings` crate only allows building `skia` with bundled libraries
    if OS.linux?
      ENV["SKIA_USE_SYSTEM_LIBRARIES"] = "1"
      ENV["CLANG_PATH"] = which(ENV.cc) # force bindgen to use superenv clang to find brew libraries
      # GN doesn't use CFLAGS so pass extra paths using superenv
      ENV.append_path "HOMEBREW_INCLUDE_PATHS", formula_opt_include("freetype")/"freetype2"
      ENV.append_path "HOMEBREW_INCLUDE_PATHS", formula_opt_include("harfbuzz")/"harfbuzz"
    end

    # Optimizations recommended by upstream:
    # https://github.com/slint-ui/slint/blob/master/.github/workflows/cpp_package.yaml
    ENV["CARGO_INCREMENTAL"] = "false"
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "fat"
    ENV["CARGO_PROFILE_RELEASE_CODEGEN_UNITS"] = "1"

    extra_cmake_args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DSLINT_FEATURE_COMPILER=OFF
      -DSLINT_FEATURE_RENDERER_SKIA=ON
      -DSLINT_FEATURE_RENDERER_SKIA_OPENGL=ON
    ]
    extra_cmake_args << "-DSLINT_FEATURE_RENDERER_SKIA_VULKAN=ON" if OS.linux?

    system "cmake", "-S", ".", "-B", "build", *extra_cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <slint.h>
      int main() {
          return 0;
      }
    CPP

    system ENV.cc, "test.cpp", "-std=c++20", "-I#{include}/slint", "-L#{lib}", "-lslint_cpp", "-o", "test"
    system "./test"
  end
end
