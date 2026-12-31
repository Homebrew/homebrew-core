class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "3684980cb491dfc4ac1c958b810842989e222a6769bfbe68f859cec9f853a576"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    manifest_sha256 "30c26ecf072518dad3325c79c3f0a8136ec926bfe5dd72df6012b54a2356ee45"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6523560a7de3fad48d151ffe4ab4335429548e0fb66a6434fc0778220d77af1f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "588ee2cf63d107da457cc7f4b9427bdacf7c022b650e5f09fbd24c8379dcd0cf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6cf72d0b9692fec07d4312ab62949dce4fc5d1cf89b8f689c69c19a42928a2d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4bd957ad38ee37326d97d0a9942128b93389f35ed3b30b5b5293090d586959b7"
    sha256 cellar: :any,                 x86_64_linux:      "77657e1f7234ffacd264fbed1c1d94c446f752ad9715b43cd1f5398b9027e797"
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
