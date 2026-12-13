class Badread < Formula
  desc "Long read simulator that can imitate many types of read problems"
  homepage "https://github.com/rrwick/Badread"
  url "https://github.com/rrwick/Badread/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "d5fbde8fb3b7c23e9141e23917ccf69824b600c09354aeae4344623d5b2902ae"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "8b66b927a122be57e8b5d43cdcd95e9c1664dbe876478276561877c9d314666d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dbd8e1b9778e8e53e2d49daa6b3b7503b116b16a63ec8a56eb596191cb6badc1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2e2c7891de91a0fc9fdb84b9d38c8f481b8b194c040b5563959cce6b26e68f85"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f495ad4005bb2f8ef8e13e4910da94fc71095546d9f337c50b8ad4cbed0b98a8"
    sha256 cellar: :any,                 arm64_linux:       "3aca5dab616cf4480159d08bf095f6c3d0a3b329b1485e30084fe65207d69867"
    sha256 cellar: :any,                 x86_64_linux:      "4dee5736e6b6598aa5c17ed165111e54bee0d12a5d7d9b7cceaf6ddffb073bde"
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
