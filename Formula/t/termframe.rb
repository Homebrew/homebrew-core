class Termframe < Formula
  desc "Terminal output SVG screenshot tool"
  homepage "https://github.com/pamburus/termframe"
  url "https://github.com/pamburus/termframe/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "9f4ff2e0df0767287abdb76c35fc5470264ee2cab5b9cf2e1ab47c85325c9e40"
  license "MIT"
  head "https://github.com/pamburus/termframe.git", branch: "main"

  bottle do
    manifest_sha256 "4d6874cc7e5d69e588b2269c7893625c6e58d3868693028c2b4274a07252e412"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b2aa31a4e99f6ff189cbc594a1b3e718a736a004386335d664073b326b669504"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a9b9e871fff37b84b06065acaa02f1467ab8c3d80a3b943eeb9e0e6014f71387"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "68a13d3719a17e9b47f9e9920fa45c856e516be0b687d820ef3c3200b89cd39f"
    sha256 cellar: :any,                 arm64_linux:       "5d3b4e35821009bba1c8455cecf21b811a62439c783c932f7816dff86d0f0738"
    sha256 cellar: :any,                 x86_64_linux:      "6806d7d4654e0511b543db8e4fa0570befc57bb1ed1aa23a3dbf400a9aeba51c"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # `test do` block downloads fonts.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    system bin/"termframe", "-o", "hello.svg", "--", "echo", "Hello, World"
    assert_path_exists testpath/"hello.svg"
  end
end
