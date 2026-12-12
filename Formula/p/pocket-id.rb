class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.0.0.tar.gz"
  sha256 "6f4e86c9920fa4955217a375a1e0d0f1ecbacca5c14f3a233ae4fa236d2ef9c8"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "be9c2fd0c189315b56a328dc6f302540e8310b7327204f8cc66a8ba3b4109efd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d9f502dd573d49b7a098c2bea1c89581f3fb366f04222613062237da6cffadac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "933ea3b8c89764734665199f4a5a69cd71bcb20a7865dabce1414c21a654c51a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "de32bca09618006d654552d028f02967d5f9a6803c7e8cb0743d01d9a0a73350"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9b103b4269b403700854cc8d89d3cb9590b2b393448ffaeafaf2ed88d15d732a"
    sha256 cellar: :any,                 x86_64_linux:      "45f33ed04b51e8578baed0104e2ddbe5188a439c1f1997e9e39d9886abd7f5cb"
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
