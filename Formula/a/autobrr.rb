class Autobrr < Formula
  desc "Modern, easy to use download automation for torrents and usenet"
  homepage "https://autobrr.com/"
  url "https://github.com/autobrr/autobrr/archive/refs/tags/v1.93.0.tar.gz"
  sha256 "06a09730066f1aaea260df215bc64e646d703ec2be99fe6c808f235ec40739ae"
  license "GPL-2.0-or-later"
  head "https://github.com/autobrr/autobrr.git", branch: "develop"

  bottle do
    manifest_sha256 "e6b73dda68b73d26cb799cd2a4adf6669b087527eacd6330508ca569831a683b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a8d327707eaa3d7b6645fbb5adf0ec5704791f1907d354f1767cad9a79949f1c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0841f8245b6a248cfdad8e9170d6d9a50af73787ec404eeb69038f93a9049c56"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "026fd9508fd74b4f603f9e837cdb40f663b66f79def6c7354eb356bf2c2021d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ee5d0fd9fc9c165c4170933e4d72fcc9c014fb85fafd30f59a4066e0dea45d34"
    sha256 cellar: :any,                 x86_64_linux:      "cbbf58355a168ae15a81caffdb1b1b2b8841b8ff399ef976cd5c153fd512155a"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  allow_network_access! :test

  def fetch
    system "pnpm", "with", "current", "--dir", "web", "fetch"
    system "go", "mod", "download"
  end

  def install
    system "pnpm", "--offline", "with", "current", "--dir", "web", "install", "--frozen-lockfile"
    system "pnpm", "with", "current", "--dir", "web", "run", "build"

    system "go", "build", *std_go_args(output: bin/"autobrr", ldflags: :goreleaser), "./cmd/autobrr"
    system "go", "build", *std_go_args(output: bin/"autobrrctl", ldflags: :goreleaser), "./cmd/autobrrctl"

    (var/"autobrr").mkpath
  end

  service do
    run [opt_bin/"autobrr", "--config", var/"autobrr/"]
    keep_alive true
    log_path var/"log/autobrr.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/autobrrctl version")

    port = free_port

    (testpath/"config.toml").write <<~TOML
      host = "127.0.0.1"
      port = #{port}
      logLevel = "INFO"
      checkForUpdates = false
      sessionSecret = "secret-session-key"
    TOML

    with_test_process(bin/"autobrr", "--config", testpath/"") do
      sleep 4
      system "curl", "-s", "--fail", "http://127.0.0.1:#{port}/api/healthz/liveness"
    end
  end
end
