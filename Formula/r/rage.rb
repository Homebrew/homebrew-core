class Rage < Formula
  desc "Simple, modern, secure file encryption"
  homepage "https://str4d.xyz/rage"
  url "https://github.com/str4d/rage/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "de27faca0514d83d89ab42cd52657e263b0e0b4434accb621cf571df6a803ff8"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/str4d/rage.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6281135794f396ce7e23b4332161ffaeeccb1184d5a2cd6cbbaeb30c54a7387f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2380dce7855fe83cb03040995a13b3b6533f5b720d4a3637154c6cabd951a6ad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9a5dc411723d60f323518d0ab277b462cf579cdf3858de540ac081fb643decdf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35f7d41107d4afdac179f8716a9d97250152d831f9cf6e711bd25e51578632cf"
    sha256 cellar: :any,                 arm64_linux:       "b21b48e290cf145dabf4b6b2dd109d4bfcd635079706f318d81a6beab9079a98"
    sha256 cellar: :any,                 x86_64_linux:      "bb636d8b0392c2fc9a5b6d0064613bbb50fd2da9e310549b2d4379c72ff787aa"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "rage")
  end

  test do
    # Test key generation
    system bin/"rage-keygen", "-o", testpath/"output.txt"
    assert_path_exists testpath/"output.txt"

    # Test encryption
    (testpath/"test.txt").write("Hello World!\n")
    system bin/"rage", "-r", "age1y8m84r6pwd4da5d45zzk03rlgv2xr7fn9px80suw3psrahul44ashl0usm",
      "-o", testpath/"test.txt.age", testpath/"test.txt"
    assert_path_exists testpath/"test.txt.age"
    assert_equal "age-encryption.org/v1", File.open(testpath/"test.txt.age", &:gets).chomp

    # Test decryption
    (testpath/"test.key").write("AGE-SECRET-KEY-1TRYTV7PQS5XPUYSTAQZCD7DQCWC7Q77YJD7UVFJRMW4J82Q6930QS70MRX\n")
    assert_equal "Hello World!", shell_output("#{bin}/rage -d -i #{testpath}/test.key #{testpath}/test.txt.age").strip
  end
end
