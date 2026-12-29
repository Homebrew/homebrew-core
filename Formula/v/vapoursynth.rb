class Vapoursynth < Formula
  include Language::Python::Virtualenv

  desc "Video processing framework with simplicity in mind"
  homepage "https://www.vapoursynth.com"
  url "https://files.pythonhosted.org/packages/e4/9d/b6cd6efdcb337aacd3a18726a9f9dd2b82c58434caf50826378de81960da/vapoursynth-83.tar.gz"
  sha256 "f3aa83bb4497893f3183b69393edb2ebd2fa904696e11f0f2341ba3b9d87f365"
  license "LGPL-2.1-or-later"
  compatibility_version 2
  head "https://github.com/vapoursynth/vapoursynth.git", branch: "master"

  bottle do
    manifest_sha256 "3008dac0bf235549935d1c5a2bfda01bc1391dc9303b19fd4bce45c2a51e6d85"
    sha256               arm64_golden_gate: "0fd4d993dd31a14a2b90084c0fbe4f66cbc8cffd9c61ae131d9bc1c2b6b367da"
    sha256               arm64_tahoe:       "e6f2b067cefa89a7d3791cc06be03f89ed0aced430ab54ec1764905462b57923"
    sha256               arm64_sequoia:     "931c39eb45fb30900637f1f08cccec753225b1f82322907eb34f33070cb4f386"
    sha256 cellar: :any, arm64_linux:       "8facb76efb8134f813c7e541b6499c93d31596fd2eeab428142c14aeead1d5fa"
    sha256 cellar: :any, x86_64_linux:      "f05dfebd2cc4bc0ca8f05820e850420d63340853dbd684a0a324177b9059f57e"
  end

  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "vulkan-headers" => :build
  depends_on "python@3.15"
  depends_on "zimg"

  # std::to_chars requires at least MACOSX_DEPLOYMENT_TARGET=13.3
  # so it is possible to avoid LLVM dependency on Ventura but the
  # bottle would have issues if system was on macOS 13.2 or older.
  on_ventura :or_older do
    depends_on "llvm"
    fails_with :clang
  end

  on_linux do
    depends_on "patchelf" => :build
  end

  # Upstream pins the shader compiler to keep the accepted GLSL dialect stable.
  resource "glslang" do
    url "https://github.com/KhronosGroup/glslang/archive/refs/tags/vulkan-sdk-1.4.370.0.tar.gz"
    sha256 "c0e4fff6c3399ef024b01c26153763e31ac82306709c5fb02da43f37407d1e4c"

    livecheck do
      url :url
      regex(/^vulkan-sdk-(\d+(?:\.\d+)+)$/i)
    end
  end

  allow_network_access! :build

  def install
    ENV.runtime_cpu_detection
    ENV.prepend "LDFLAGS", "-L#{formula_opt_lib("llvm")}/c++" if OS.mac? && MacOS.version <= :ventura

    resource("glslang").stage("subprojects/glslang")
    cp_r Dir["subprojects/packagefiles/glslang/*"], "subprojects/glslang"

    # NOTE: Cannot `pip install` into prefix as VapourSynth expects a standard
    # installation and won't work with Homebrew's symlink directory structure.
    venv = virtualenv_install_with_resources(without: "glslang")
    (prefix/Language::Python.site_packages(python3)/"homebrew-vapoursynth.pth").write venv.site_packages

    # Automatically load plugins installed in separate formulae
    vapoursynth = venv.site_packages/"vapoursynth"
    vapoursynth.install_symlink HOMEBREW_PREFIX/Language::Python.site_packages(python3)/"vapoursynth/plugins"

    # Add compatibility symlinks to help dependents find VapourSynth
    (lib/"pkgconfig").install_symlink vapoursynth/"pkgconfig/vapoursynth.pc" # needed by mpv.pc
  end

  def caveats
    <<~EOS
      This formula does not contain optional filters that require extra dependencies.
      To use vapoursynth.core.bs, execute:
        brew install vapoursynth-bestsource
      To use vapoursynth.core.ocr, execute:
        brew install vapoursynth-ocr
      To use vapoursynth.core.sub, execute:
        brew install vapoursynth-sub
      To use vapoursynth.core.ffms2, execute:
        brew install ffms2
      For more information regarding plugins, please visit:
        https://www.vapoursynth.com/doc/installation.html#plugins-and-scripts
    EOS
  end

  test do
    system python3, "-c", "import vapoursynth"
    system bin/"vspipe", "--version"
  end
end
