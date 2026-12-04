class Autobrr < Formula
  desc "Modern, easy to use download automation for torrents and usenet"
  homepage "https://autobrr.com/"
  url "https://github.com/autobrr/autobrr/archive/refs/tags/v1.92.0.tar.gz"
  sha256 "79b7e53b064e619c60a7cf40a1d99a92a711378f1f53321a06909127902d8f02"
  license "GPL-2.0-or-later"
  head "https://github.com/autobrr/autobrr.git", branch: "develop"

  bottle do
    manifest_sha256 "22b0092ef7dcb256d8caac76821611c8e8419f51f29a0df3e19f8795f3f39cf7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bf06a694caa3a5fe01460de1eca4ae61cea112bc0e2696211eee0ab3cdd83d37"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4185149804bbcb16f856eff1291d6ab8c643c4a004611634f07561ae21845388"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4013028f1cc4e4eb097f3a433929a8ad7d81a1919954216ba54e53c624ef5429"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "18fac9d6f7db8d14cf7b8323b08bca93951447d471c10b667f74c10d4213cda4"
    sha256 cellar: :any,                 x86_64_linux:      "2a05f053e6568af1b64bdb67f0f93fff3d4e38858bdd5977eb1e7228740771d6"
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
