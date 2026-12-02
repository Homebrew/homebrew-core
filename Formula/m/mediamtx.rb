class Mediamtx < Formula
  desc "Zero-dependency real-time media server and media proxy"
  homepage "https://mediamtx.org"
  # need to use the tag to generate the version info
  url "https://github.com/bluenviron/mediamtx.git",
      tag:      "v1.22.0",
      revision: "b6e9d9076ea41cb6bf40a45b55a8fc7dc95166f9"
  license "MIT"
  head "https://github.com/bluenviron/mediamtx.git", branch: "main"

  bottle do
    manifest_sha256 "2478a768bae3ab641a0dee2c95f8fd0dbff87ae9ff408c69f0d5de9b77512590"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "caba92d01143ec4b529124eb507ecd07f5b9631d72e860e38f6c61f69763a126"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "caba92d01143ec4b529124eb507ecd07f5b9631d72e860e38f6c61f69763a126"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "caba92d01143ec4b529124eb507ecd07f5b9631d72e860e38f6c61f69763a126"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d934227c5a4e320fbccb2a030e1c1b0600a570bc345eddf6afc79c3d50d9f225"
    sha256 cellar: :any,                 x86_64_linux:      "e71ddedbf0465e8a1e5e7542b2a0412edcc63e9f8f3bfc80d01ffa03a5d6fa9c"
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
