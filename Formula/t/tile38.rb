class Tile38 < Formula
  desc "In-memory geolocation data store, spatial index, and realtime geofence"
  homepage "https://tile38.com/"
  url "https://github.com/tidwall/tile38.git",
      tag:      "1.39.0",
      revision: "091dd6b27af600b071538180155ed708619bb4fb"
  license "MIT"
  head "https://github.com/tidwall/tile38.git", branch: "master"

  bottle do
    manifest_sha256 "c65e975028bd720f060b8cc2f3f6cde55d4386348f4c9eb6f4ab66a7fc380dff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca56941d33fcae45662067df48098f6c81b58ed01d19bc50331194b7de6c23f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd6d68224fd54f5ae430b074360c68f99c537835b7e88b25d070a56ffe55079b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35754be5cd63584fb0843abe40f82be931a49f4c48933db982d7df95c114f54f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5b6fd9234285d564b21b246d2bdd1e89e794c72bf3de60944fbb339a22e6634c"
    sha256 cellar: :any,                 x86_64_linux:      "b67f33742da9f1355383be9f63547b1fa74146aac10c50e6fac6442df24a0cd5"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/tidwall/tile38/core.Version=#{version}
      -X github.com/tidwall/tile38/core.GitSHA=#{Utils.git_short_head}
    ]

    system "go", "build", *std_go_args(ldflags:, output: bin/"tile38-server"), "./cmd/tile38-server"
    system "go", "build", *std_go_args(ldflags:, output: bin/"tile38-cli"), "./cmd/tile38-cli"

    # Make sure the data directory exists
    (var/"tile38/data").mkpath
  end

  service do
    run [opt_bin/"tile38-server", "-d", var/"tile38/data"]
    keep_alive true
    working_dir var
    log_path var/"log/tile38.log"
    error_log_path var/"log/tile38.log"
  end

  test do
    port = free_port
    with_test_process(bin/"tile38-server", "-q", "-p", port.to_s, signal: "HUP") do
      sleep 2
      # remove `$408` in the first line output
      json_output = shell_output("#{bin}/tile38-cli -p #{port} server")
      tile38_server = JSON.parse(json_output)

      assert_equal tile38_server["ok"], true
      assert_path_exists testpath/"data"
    end
  end
end
