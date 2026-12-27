class Viu < Formula
  desc "Simple terminal image viewer written in Rust"
  homepage "https://github.com/atanunq/viu"
  url "https://github.com/atanunq/viu/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "4edb8a699533eee0bb2f17ee96d276c43d144ec5b5a3a16c726acaa31d828886"
  license "MIT"
  head "https://github.com/atanunq/viu.git", branch: "master"

  bottle do
    manifest_sha256 "28ee8aafd8c73d55c0296c5e63734b136ad88a39f12eaa4dbfa49a977d7f5108"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "32bfec646c93be05833a5ff518c7bfb68033a0ac0575867b41c653457301ce77"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "137eba3486d0b7a6622d93d945e5acf159e6b83970bc31cb7337b230adf8d252"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba57ac19e7535c7f1a7e084243b42112a4f196b8bbc895a033f487d5eaf0dc31"
    sha256 cellar: :any,                 arm64_linux:       "e9407268fb2ba2b100b937b352bcc5afebfdb6ba11cebcd9d379f66c0b0abd83"
    sha256 cellar: :any,                 x86_64_linux:      "be906014eaf59784ae86cad6d642cb99da82a319a360efade2a74603dd9611af"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    expected_output = "\e[0m\e[38;5;202m▀\e[0m"
    output = shell_output("#{bin}/viu --blocks #{test_fixtures("test.jpg")}").chomp
    assert_equal expected_output, output
  end
end
