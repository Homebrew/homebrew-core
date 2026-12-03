class DirectxHeaders < Formula
  desc "Official DirectX headers available under an open source license"
  homepage "https://devblogs.microsoft.com/directx/"
  url "https://github.com/microsoft/DirectX-Headers/archive/refs/tags/v1.621.0.tar.gz"
  sha256 "fbf062d3ab260a94661bbeb1309701061bb1c0e6017f7708f91a1b9a0812980b"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "35227741c6ce2766e6aeae5509c37ff5e8f83b09834d14e12bd3fad65d28176e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ec4daa48b721b3e2712f2a0db5cb8eb609893c6ec1a2c0f6251361f476d899f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "98db069bedc2dea7be49ecd393dc81dfab85fe44964dd4a421a0c66dd998a983"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11af358f8cfc6e0f17efc3f8e6db5dc58580ff137ec327391a9cb0ce08125186"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b563aa05e4cf4e72f355f4fd7b4ca416bba1032afe764e2fe435a61fea3883ef"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9142acdbccb6bf960ddf23eb70116dd8124764711502085a1ce3e34078e19e45"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "mingw-w64" => :test

  resource "test.cpp", :test do
    url "https://raw.githubusercontent.com/microsoft/DirectX-Headers/a7d19030b872967c4224607c454273a2e65a5ed4/test/test.cpp"
    sha256 "6ff077a364a5f0f96b675d21aa8f053711fbef75bfdb193b44cc10b8475e2294"
  end

  # Fix MinGW build of `d3dx12.h`
  patch do
    url "https://github.com/microsoft/DirectX-Headers/commit/09e4320d10cc7c14fc3b6034a24b6ab48017315e.patch?full_index=1"
    sha256 "ac6d669e8b0a96a6f3d3477950db15ed2e9ce506bc7f94fbd668b197fb66ed38"
    type :unofficial
    resolves "https://github.com/microsoft/DirectX-Headers/pull/306"
  end

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Dbuild-test=false", *std_meson_args
    system "meson", "compile", "-C", "build"
    system "meson", "install", "-C", "build"
  end

  test do
    resource("test.cpp").stage testpath

    ENV.remove_macosxsdk if OS.mac?

    system formula_opt_bin("mingw-w64")/"x86_64-w64-mingw32-g++", "-I#{include}", "-c", "test.cpp"
  end
end
