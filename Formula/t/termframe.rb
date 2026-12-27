class Termframe < Formula
  desc "Terminal output SVG screenshot tool"
  homepage "https://github.com/pamburus/termframe"
  url "https://github.com/pamburus/termframe/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "1f3b77d6bedca4f4fc62523f2ebea29985986937296966c8159584057b91cdc3"
  license "MIT"
  head "https://github.com/pamburus/termframe.git", branch: "main"

  bottle do
    manifest_sha256 "5ec91d248e411a3089bae23662295725dd4668d760bdf36abb2b9c6a6106bbc2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7992eee3a7c7e5e2ad5335fc4eeb0b01388a729c062e835cbfeabd3d66d7923c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d32f36792a3fbd74ac8b9e7a38469610477046e372a3db9776821af7b6611c26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "188243cff949ff714f15062f29ef54cdd8507ba0c904c770f7435c32b38a0d3e"
    sha256 cellar: :any,                 arm64_linux:       "68e430635c3f036daf4ca82179798070fe55a3dbab089e611bf126f5603b8dae"
    sha256 cellar: :any,                 x86_64_linux:      "8e5f33bc4807b6f044a3ca3bf736cd12964f7bc464b46d173b34357e915ea3d8"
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
