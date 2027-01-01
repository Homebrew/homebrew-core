class Deark < Formula
  desc "File conversion utility for older formats"
  homepage "https://entropymine.com/deark/"
  url "https://entropymine.com/deark/releases/deark-1.7.4.tar.gz"
  sha256 "ec0aa7145996e3bae6251423e4074b17e0e14c37a460761f6f3a3eb701e41267"
  license "MIT"

  livecheck do
    url "https://entropymine.com/deark/releases/"
    regex(/href=.*?deark[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "07e73277b3ef4745561c6ac1b4f4b508570e7282b3b095da1f4b1deae6f5e64a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad46446882150dce7126a18c6173b7617cd8c064cdf6c050593b7864d3828a98"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "49918c2f87a2ba5343acf0578eb51b42aabd5acb4b05881bcde23fb40ea80f8b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd8acc1882f3e86f53423197610f0a2f9d141eeb5c23d6294f283cdaa5413fc2"
    sha256 cellar: :any,                 arm64_linux:       "87d210cc6cb6e1e04cb113cb390b87828f5737e0ca8d1f0184036e7f080222ae"
    sha256 cellar: :any,                 x86_64_linux:      "8855c4af47042b114e14d5e14c12561cbd98cf09b2369e164996e3aa49935255"
  end

  deny_network_access!

  def install
    system "make"
    bin.install "deark"
  end

  test do
    (testpath/"test.gz").write <<~EOS.unpack1("m")
      H4sICKU51VoAA3Rlc3QudHh0APNIzcnJ11HwyM9NTSpKLVfkAgBuKJNJEQAAAA==
    EOS
    system bin/"deark", "test.gz"
    file = (testpath/"output.000.test.txt").readlines.first
    assert_match "Hello, Homebrew!", file
  end
end
