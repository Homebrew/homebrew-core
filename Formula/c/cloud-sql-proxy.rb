class CloudSqlProxy < Formula
  desc "Utility for connecting securely to your Cloud SQL instances"
  homepage "https://github.com/GoogleCloudPlatform/cloud-sql-proxy"
  url "https://github.com/GoogleCloudPlatform/cloud-sql-proxy/archive/refs/tags/v2.28.4.tar.gz"
  sha256 "95c522af4f71ab29483b7c27d02e762b47ce2a97315369afd885537bbbc639d2"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/cloud-sql-proxy.git", branch: "main"

  bottle do
    manifest_sha256 "c2367afb0342db0957b75e8aa2c0187c338520aaa565e57add139e90bdcd84f5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "845d634a8897980a316d3b81c0c52debf2f669f0a02c0fc9b31e029bb4ed6849"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e572d387f17055521d2ebc413d22190c143ef7bd19403b3855cd176cc2cc3949"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f2250e330e91d1d777fa3a0ac06613b61a35706db818ff889c4f200ddccde714"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9bd21b9ddadf6d574a4801562cb71291594a07176fb896a0b4b60968b94e03e9"
    sha256 cellar: :any,                 x86_64_linux:      "b327bfd74d163ac2407ec8f6b4801eb662f7f72334325ef6c36e3845b215501d"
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
