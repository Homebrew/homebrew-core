class KamalProxy < Formula
  desc "Lightweight proxy server for Kamal"
  homepage "https://kamal-deploy.org/"
  url "https://github.com/basecamp/kamal-proxy/archive/refs/tags/v0.10.4.tar.gz"
  sha256 "8cef2b9ecb09b5bebc924225efd71ce547e07d172009c7c7d111cca1f64d1654"
  license "MIT"
  head "https://github.com/basecamp/kamal-proxy.git", branch: "main"

  bottle do
    manifest_sha256 "79285162d5f88ef59ef930f6c566208bc6f0c040bce87f7ca0712fd21618386d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "48cc1278de7891193f1a0b8cd543debd7f0706219a488dac4ad920250ad74ca0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "512f4dbceac78fdae57c387a2fc7b0850bd1b967892c541023498092fe507a29"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8dff7c9ebefc27fbf46260916935d1bb81c88c1c1f8db434a574786563dca60c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6c7c8e5b44f9e87c3a54f5a28a037fb00c17b233573b621ea1d3cff73eb77f4d"
    sha256 cellar: :any,                 x86_64_linux:      "ea55242f1a4009d6eeddf2efa0ba7943630d9e378fa978a0826a54700ed1124f"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/kamal-proxy"
  end

  test do
    assert_match "HTTP proxy for zero downtime deployments", shell_output(bin/"kamal-proxy")

    read, write = IO.pipe
    port = free_port
    with_test_process(bin/"kamal-proxy", "run", "--http-port=#{port}", out: write, signal: "HUP") do
      system "curl -A 'HOMEBREW' http://localhost:#{port} > /dev/null 2>&1"
      sleep 2

      output = read.gets
      assert_match "Starting kamal-proxy", output
    end
  end
end
