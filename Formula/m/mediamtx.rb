class Mediamtx < Formula
  desc "Zero-dependency real-time media server and media proxy"
  homepage "https://mediamtx.org"
  # need to use the tag to generate the version info
  url "https://github.com/bluenviron/mediamtx.git",
      tag:      "v1.22.1",
      revision: "1ac538a05a29c3050c46f159c56f1dbf57bfbb25"
  license "MIT"
  head "https://github.com/bluenviron/mediamtx.git", branch: "main"

  bottle do
    manifest_sha256 "18570ca54298daf00aea0552dce0ca112ef73062e9dd0d13f1695fe0346ea110"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "333962c8ed29ba2366dc7105a5290c4a43a9596a3308fa6b804d3ad0ada29981"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "333962c8ed29ba2366dc7105a5290c4a43a9596a3308fa6b804d3ad0ada29981"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "333962c8ed29ba2366dc7105a5290c4a43a9596a3308fa6b804d3ad0ada29981"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cfff568fcbda0354e1de4f3910195e6e0d1caf804fe6e5ba5b3faaf53adfd9b4"
    sha256 cellar: :any,                 x86_64_linux:      "a86971ed2917f0d16ce1823a604b4cc0fb8f3b68400a55e79bfe94ad4de41acc"
  end

  depends_on "go" => :build

  # `test do` block queries the API of a local mediamtx server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
    system "go", "generate", "./..."
  end

  def install
    system "go", "build", *std_go_args

    # Install default config
    pkgetc.install "mediamtx.yml"
  end

  service do
    run [opt_bin/"mediamtx", etc/"mediamtx/mediamtx.yml"]
    keep_alive true
    working_dir HOMEBREW_PREFIX
    log_path var/"log/mediamtx/output.log"
    error_log_path var/"log/mediamtx/error.log"
  end

  test do
    port = free_port

    # version report has some issue, https://github.com/bluenviron/mediamtx/issues/3846
    assert_match version.to_s, shell_output("#{bin}/mediamtx --help")

    mediamtx_api = "127.0.0.1:#{port}"
    pid = spawn({ "MTX_API" => "yes", "MTX_APIADDRESS" => mediamtx_api }, bin/"mediamtx", pkgetc/"mediamtx.yml")
    sleep 3

    # Check API output matches configuration
    curl_output = shell_output("curl --silent http://#{mediamtx_api}/v3/config/global/get")
    assert_match "\"apiAddress\":\"#{mediamtx_api}\"", curl_output
  ensure
    Process.kill("TERM", pid)
    Process.wait pid
  end
end
