class CloudSqlProxy < Formula
  desc "Utility for connecting securely to your Cloud SQL instances"
  homepage "https://github.com/GoogleCloudPlatform/cloud-sql-proxy"
  url "https://github.com/GoogleCloudPlatform/cloud-sql-proxy/archive/refs/tags/v2.28.2.tar.gz"
  sha256 "d524434b5e8f820681d263f865779fcff29e80754fd22de7e20cffb6d182acab"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/cloud-sql-proxy.git", branch: "main"

  bottle do
    manifest_sha256 "6b8b31121b2fc2e2ece1f086d2d88c0f72996b120b4f6dcf9dfa3e924786d047"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3fd8f8fdf7767ddbcd6e1869db6c1161748ab2906636008984be37d443452e2b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8883fdf79ec212c42eab6a585ed6089806787c56251a9b1276f3cf7bda9b3e01"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "09f7fcf9ecbf6d28e554d7b0b4c62db7d0ecc42d385fabf6c844f166122b947c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "634fec7414c52a3a5fb0e8e53f6ba54cc457fc0f517930b2ebcb69e3fc40c63a"
    sha256 cellar: :any,                 x86_64_linux:      "5fcc973d33a430989e87f90b28576091628b915085d5642302f24995196db0a7"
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
