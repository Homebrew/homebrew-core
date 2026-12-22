class CloudSqlProxy < Formula
  desc "Utility for connecting securely to your Cloud SQL instances"
  homepage "https://github.com/GoogleCloudPlatform/cloud-sql-proxy"
  url "https://github.com/GoogleCloudPlatform/cloud-sql-proxy/archive/refs/tags/v2.28.3.tar.gz"
  sha256 "badb2859a320b0da4d700f623260d4685744c4ce6992f8fd6e7ab67933293aba"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/cloud-sql-proxy.git", branch: "main"

  bottle do
    manifest_sha256 "b3361f118b8a49c02a68946ba513036bdf47f8df0282bb3933d7782102411f71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "116607c215c1325cdecf5d6ee0aa5702d70047b22d32100f68bd4fbec83e2011"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "448b5a092b14c61ecdd67c47d2169454e08545c3bac775887435599ac2ef6fbb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c5698be23603a4041799ce29ff8c265398dbbe41a5e0ae4a9ceab4f77a1d9cc3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "37d70377d331e3fc34a6ab904c7756ee3e454e85dabee8632573205f2c6e1950"
    sha256 cellar: :any,                 x86_64_linux:      "931de17d5851c02bf2d7afd97287763256e6bd77fc3ee384d9505973bce5c811"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"cloud-sql-proxy", shell_parameter_format: :cobra)
  end

  test do
    assert_match "cloud-sql-proxy version #{version}", shell_output("#{bin}/cloud-sql-proxy --version")
    assert_match "could not find default credentials", shell_output("#{bin}/cloud-sql-proxy test 2>&1", 1)
  end
end
