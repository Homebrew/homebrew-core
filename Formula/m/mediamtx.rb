class Mediamtx < Formula
  desc "Zero-dependency real-time media server and media proxy"
  homepage "https://mediamtx.org"
  # need to use the tag to generate the version info
  url "https://github.com/bluenviron/mediamtx.git",
      tag:      "v1.23.0",
      revision: "0127b6324b581efb6d3400dcd800b7c94b012a31"
  license "MIT"
  head "https://github.com/bluenviron/mediamtx.git", branch: "main"

  bottle do
    manifest_sha256 "71fe5e863ef1a722b941f72007ecedb7a11b48452b97015203553a082b1ea565"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "70d1364ba3687cec561dc66a559e4a715e7b2f621edec6640b8ba5480c94c15e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "70d1364ba3687cec561dc66a559e4a715e7b2f621edec6640b8ba5480c94c15e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "70d1364ba3687cec561dc66a559e4a715e7b2f621edec6640b8ba5480c94c15e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "290d90c178d04ad20630c8713dded9a72d64baf8ec957b4705e36e72b4de3f7a"
    sha256 cellar: :any,                 x86_64_linux:      "023239074b8c48aef08c6be3aa6882588d135b6ff0802e0f8556e862e2cddc9d"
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
