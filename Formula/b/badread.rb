class Badread < Formula
  desc "Long read simulator that can imitate many types of read problems"
  homepage "https://github.com/rrwick/Badread"
  url "https://github.com/rrwick/Badread/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "d5fbde8fb3b7c23e9141e23917ccf69824b600c09354aeae4344623d5b2902ae"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "4c735ae1a9aee9906833ccfd8a84be93778b9cd47813a643edf4ba262ce97dee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7cdb0f92903f07557ac3a79fdaf9d4217c1bb7f763f48e769a4a7a0d54914dd5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2bb8d984f5980457f37533b08732fc31f63a65b909c09eea43ff2fb518402ff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "512e9b1c4cab516ccdb1771482c57ae3f9c9204e126c818984cda1d15d0ef5cd"
    sha256 cellar: :any,                 arm64_linux:       "0f545a3c8ea2aa4f5c5abd37cc5acb4bf7ad11e941448a9866002ea5a64cd273"
    sha256 cellar: :any,                 x86_64_linux:      "e8ddd468f896d5b1620a3be1c5212fe60ddb28df631cc105196ffcfcad4a5e30"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    (pkgshare/"test").install Dir["tests/data/*"]
  end

  test do
    cp pkgshare/"test/test_ref_2.fasta", testpath
    output = shell_output("#{bin}/badread simulate --reference test_ref_2.fasta --quantity 1x")
    assert_match "error-free_length", output
  end
end
