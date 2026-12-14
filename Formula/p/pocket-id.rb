class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "2ecdee7517f9dd6fae8d8ee6db4fb6ce5ed85b6cbd552fb2a2195d94acfa8bce"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    manifest_sha256 "69811bcdc60bde43678a4e4faee5256261f989e050ce0430c32536a11c336dce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b7314231da5b09fd10775359053b23e4c1d3c5488b6653bf0c9f39522abbdf29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ef12e0612de161914b5b2b6f1e5c3a04e4606dda9aabc7b3a0790b0fb25b5cd2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "823b4bda4a70a121ea423e45861f50d06deda24e9b80d67af9b60903faf5a888"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a09e5434137b5e2b98ff59379853e35cd0aee3bb9777d3a6fcbea76c0e3607ef"
    sha256 cellar: :any,                 x86_64_linux:      "af9db5a1f4d4ff23757be9d99a1c64fcbe4d02829536795203bfd74828829a83"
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
