class Badread < Formula
  desc "Long read simulator that can imitate many types of read problems"
  homepage "https://github.com/rrwick/Badread"
  url "https://github.com/rrwick/Badread/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "1efbab73ef5da64beeff0bca2f61853f9406c8fe1e6abb0bcf4276c09081e352"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "afcbb31c7348da56ba824fa6335d8acceb8ef5def42daddf0a7a0b4c13796751"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e61bbfb362f34563599192e3da5bf65094ab0605cd80d69b631e1044dbaa6b2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "731c4528014c5a8f751c48242cfac019dbb6e8be31d72d2ef2c0dcaaa1496149"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92461228bfcaad8d4a5abd9cd3a33b1583bf8469a510b239e738d065f28ab183"
    sha256 cellar: :any,                 arm64_linux:       "c1044d08a6cf514161de74b7225e62bb9952dc4b3666564bb511bc1bd3e88314"
    sha256 cellar: :any,                 x86_64_linux:      "55c711eca56f0df71fb919f0c235fd53590fed1bbedd9db1e8cbb79c588ea1c3"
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
