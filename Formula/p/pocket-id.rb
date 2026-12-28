class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "89463d296a3eb7293b4d3f70259bf7c925fe0bb2b01cdda56eaedaa178f78137"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    manifest_sha256 "3a6f3930093dbf63da32cb1a2840f6d894a781d6b67eccbe8d2897d588903ccb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "831e7d08afd4fc50375d9162b1aa423326c84c289c6fe75e9e74528df3226ce0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2c3aefd6d3e5a8fd5c892f4ca4fc5b7afb53a93489a7326dc38367d63d5757db"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9c088f388a738b8eaba33bd0d00e6d9e7b8fcd6a9f668c81113e183c1bbbf1b7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8cf5e13d44954bf929551758d5a9b1271d04748c4050e020175bd2ccad8fa02a"
    sha256 cellar: :any,                 x86_64_linux:      "1e73759d22f8fdf343af5752fc783b62eff6496c8f30b65bbc68c58d1ce8318f"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  allow_network_access! :test

  def fetch
    system "pnpm", "with", "current", "--dir", "frontend", "install", "--frozen-lockfile", "--ignore-scripts"
    system "go", "mod", "download", "-C", "backend/cmd"
  end

  def install
    system "pnpm", "with", "current", "--dir", "frontend", "run", "build"

    ldflags = "-X github.com/pocket-id/pocket-id/backend/internal/version.Current=#{version}"
    system "go", "build", "-C", "backend/cmd", *std_go_args(ldflags:)
  end

  service do
    run [opt_bin/"pocket-id"]
    keep_alive true
    working_dir var/"pocket-id"
    log_path var/"log/pocket-id.log"
    error_log_path var/"log/pocket-id.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pocket-id version")

    port = free_port
    (testpath/"pocket-id.db").write ""
    (testpath/".env").write <<~ENV
      APP_URL=http://localhost:#{port}
      ENCRYPTION_KEY=test-key-for-ci-123456789012345678901234
      DB_CONNECTION_STRING=#{testpath}
      PORT=#{port}
    ENV

    with_test_process(bin/"pocket-id") do
      sleep 5

      system "curl", "-s", "--fail", "http://127.0.0.1:#{port}/health"
    end
  end
end
