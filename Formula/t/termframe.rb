class Termframe < Formula
  desc "Terminal output SVG screenshot tool"
  homepage "https://github.com/pamburus/termframe"
  url "https://github.com/pamburus/termframe/archive/refs/tags/v0.11.2.tar.gz"
  sha256 "39d83152886737ffa22cdd48da8ef7c48155c7ce3bc63f85127e3d20daf9077d"
  license "MIT"
  head "https://github.com/pamburus/termframe.git", branch: "main"

  bottle do
    manifest_sha256 "35d5c4be2dc3d04e8ba6c35ae0bf148442096583a94c1a7d24545d84abe80ef0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "680933835a27ee375aecedd10e1e3ef86a3ce9a88fc31e7de9f6497f562d115b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "568e4a8fb68aff93e804f8736b0b693363c4c112197f0932be2a38fb3b658352"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4c63d91761a359e055d2963af0f1e02e485fb40d2936d5ed2a369822bf46d6d2"
    sha256 cellar: :any,                 arm64_linux:       "fdede4e67d5b130045608f9dc9c0f8179cf50d17ae8b0f684bb7a22959c7721b"
    sha256 cellar: :any,                 x86_64_linux:      "454149a71ff813535c0c186e200df01954151aadab4851bcd44e51f4689ad7e4"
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
