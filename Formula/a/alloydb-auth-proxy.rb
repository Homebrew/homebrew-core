class AlloydbAuthProxy < Formula
  desc "Utility for connecting securely to your AlloyDB instances"
  homepage "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy"
  url "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy/archive/refs/tags/v1.19.0.tar.gz"
  sha256 "8f5c99a79d1221ab84778193c74a977266fcbe3d8a78a01cbdbc928d645b93cc"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy.git", branch: "main"

  bottle do
    manifest_sha256 "ea8026f69c25c4422b0d1e7883520724d171190c403ff038feae8c5d5a6f70e1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b2e088ffaa1866d7a6670272f97dba59440e212c409b5cfd72b4c31d44efce50"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "da446d466c09c2ef71c0729237dca27977df438dcc04a99e6e6ba9c541de252f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5354da2c0ebb724cded1653b281dbfd11846ba8f19cc8a5d68edfc668b36999a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d7a4c641dd98d7318ac8b57a56bb11e87429fa25fbc30786e70b018d9fded321"
    sha256 cellar: :any,                 x86_64_linux:      "8676a0b7689e6cc2f4cca426d72c85e0858b2dfc4558189834e371038eede611"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
    generate_completions_from_executable(bin/"alloydb-auth-proxy", shell_parameter_format: :cobra)
  end

  test do
    health_port = free_port
    instance = "projects/test-project/locations/test-region/clusters/test-cluster/instances/test-instance"
    with_test_process(bin/"alloydb-auth-proxy", "--token", "test-token", "--lazy-refresh",
                      "--port", "0", "--health-check", "--http-port", health_port.to_s, instance) do
      shell_output("curl --fail --retry 5 --retry-connrefused http://localhost:#{health_port}/startup")
    end
  end
end
