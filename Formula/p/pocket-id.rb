class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.4.0.tar.gz"
  sha256 "edaca40393c915ced2dc30a23b44b9d8b4bb7d8c841d5d63f37cdccc20200003"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    manifest_sha256 "d9a2b9e2c254361f7c2cc5fa326fb27e45930e6e2c926dd4f146464f1024932e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f2181800fffa3ca68b656d6609f5839b9319d111208eed5b78933f3dcd92383c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "745eee2e97d53514fd89d905174a3af4081ce9fa1374c848c9587d41b07363c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "654dd20264ed04e85daf69584aa7f75ede8d52b1fc9182c58f79f05d21a51973"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ce32e29fcfc815a45954e8eea449d01767f939394173000e881bd01a5a1b69a3"
    sha256 cellar: :any,                 x86_64_linux:      "d53e5bf69cc1dda978f819c663238676f4b5b85597d2e1ad62f1efb01e51a1ce"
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
