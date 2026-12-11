class AlloydbAuthProxy < Formula
  desc "Utility for connecting securely to your AlloyDB instances"
  homepage "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy"
  url "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy/archive/refs/tags/v1.18.0.tar.gz"
  sha256 "2efd44c227a0a725cc2f38de129c8a82bb4c88d5f61bdc1250650aab56e253ff"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/alloydb-auth-proxy.git", branch: "main"

  bottle do
    manifest_sha256 "633bdac526acb8a827e158cefaa4d24b67307eb1b79e9dc9be4e6e13cfbad5b6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af190350baf6bf3c552a86020e48585f5b99f71445e17f585915814c996c78b9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2417467ba4897d429e92cb63f928b0aa169320de07ff0021f182a63f0c87fe5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b94fd6ba178082c4716d1fbb037a2cefcdc132ea322f24d65edc845adce7f8e8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b70ee16622ee6393bb9cb53736da545bb2c7b2a70e0cead8978adae646d478a6"
    sha256 cellar: :any,                 x86_64_linux:      "61725cd130627d97b0279d2e0b5a467611f5e8f40c3511469da7a6ae2a4bed9d"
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
