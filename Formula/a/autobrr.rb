class Autobrr < Formula
  desc "Modern, easy to use download automation for torrents and usenet"
  homepage "https://autobrr.com/"
  url "https://github.com/autobrr/autobrr/archive/refs/tags/v1.94.0.tar.gz"
  sha256 "9b28b037ad05505d626c534048c252d6e85edb0d1513d425e129e74d851fb05d"
  license "GPL-2.0-or-later"
  head "https://github.com/autobrr/autobrr.git", branch: "develop"

  bottle do
    manifest_sha256 "6109b4a4bf509f7f6f3581f8f18a912af1dd48249db8e2170b7cebf007bbd5bf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a832d1756beeff2fda213be775ee2813ab900c04ae95902d4bb9ddf4efaecda3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "08cf86933d74159008756dec5231e1dd0a7db130ad30c8d03ffc180291dfcb23"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "494fe09e0c2198d7d8cca9f2b9d485924f5a93ce7cec9b96ba85ed230f876fe8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "22e446707c469e9446167c6408d5ba7ff4b78fc2cbdb1a30719b5d3646947d06"
    sha256 cellar: :any,                 x86_64_linux:      "927c820fee49a8bc7dd94e38e4e4b654327cb86eb940c330346c577cdce5878b"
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
