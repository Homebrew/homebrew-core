class Silicon < Formula
  desc "Create beautiful image of your source code"
  homepage "https://github.com/Aloxaf/silicon/"
  url "https://github.com/Aloxaf/silicon/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "265912240fd2a75cfea1538f711c844cf27b7dfe673e5b287d7aab9852702f7d"
  license "MIT"

  bottle do
    manifest_sha256 "e1c6513fa2841b2447855e5fe08b6e9c12359fcc51c931fe4dbd7c731ba9340b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8500e4d3c773afb1c06ae49ff18824d99c61d6387761690e9f9121e193698d9a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "207e347075c676c8e5b9ebd87ee09af553802fa9ba2acc6f3c58c03169c1f306"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55239b485ad81348e53d8238a45a193e838ddbeb08d21494fcb35453ec04436d"
    sha256 cellar: :any,                 arm64_linux:       "ad13b82327bfbf1b4d25625652c7794e5f47b782e87b14c111a894be8ef7f21d"
    sha256 cellar: :any,                 x86_64_linux:      "039e9880ead1ef10649bd9e7094a44689218b8545e76f2f19b55c215f2165c6d"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "xclip"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"test.rs").write <<~RUST
      fn factorial(n: u64) -> u64 {
          match n {
              0 => 1,
              _ => n * factorial(n - 1),
          }
      }

      fn main() {
          println!("10! = {}", factorial(10));
      }
    RUST

    system bin/"silicon", "-o", "output.png", "test.rs"
    assert_path_exists testpath/"output.png"
    expected_size = [881, 640]
    assert_equal expected_size, File.read("output.png")[0x10..0x18].unpack("NN")
  end
end
