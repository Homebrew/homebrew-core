class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "6f4e86c9920fa4955217a375a1e0d0f1ecbacca5c14f3a233ae4fa236d2ef9c8"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    manifest_sha256 "3f8b737d83e5fe03c9848af58821231be7ff47c3c7418988c81dcd497c137755"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1346ee7aff724a66269272c137d02ee1724415b3b803087a16cb5f9b19e1e098"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1fd686fee17853cc552a823ee4ec047f240ad83ceeb72a87c1a34eea18ed30d0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83ebb2fadc0400696172dd63d1649daeb4b4d93daef2f000fcaf9ada9418ee5a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2e66c7cda25b968e821091ca3ecfd945374a1e9e4d4e6dccc4b861eac11035df"
    sha256 cellar: :any,                 x86_64_linux:      "409cd5a568f60277a6d39f13c75a93fb809673d6e18942bbf5e01348ba3e0d71"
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
