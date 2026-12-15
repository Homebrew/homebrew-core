class Termframe < Formula
  desc "Terminal output SVG screenshot tool"
  homepage "https://github.com/pamburus/termframe"
  url "https://github.com/pamburus/termframe/archive/refs/tags/v0.11.2.tar.gz"
  sha256 "39d83152886737ffa22cdd48da8ef7c48155c7ce3bc63f85127e3d20daf9077d"
  license "MIT"
  head "https://github.com/pamburus/termframe.git", branch: "main"

  bottle do
    manifest_sha256 "77fd7cc6deed235ae5fc63ea84dfede115e66cdc478cc7c6da459b6e94f599cd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f1c645bf3e7e31dffbb7aad713c95ace5e1edc67a74fda05fafce77dedbb9289"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "29b4463ae3fb70a8285a503a0c9d9a41e7ab566951dff35a345359185c75e19d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "339cbbf2f9a3ab2286b3037c7d2dc136c71b8162a778945a20b236e63a27d134"
    sha256 cellar: :any,                 arm64_linux:       "eeb812320874c114869aa353da17abb18a35decb273acb38eac7e0b521d8848f"
    sha256 cellar: :any,                 x86_64_linux:      "8c7b3e57cbc955a368cab7da574b462c4b648bd7e02c7f50117b497ace69c578"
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
