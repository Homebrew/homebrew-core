class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "e785a7c8186913e835855e0205746a70c3858e4494073f7f340e2d903af19a69"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    manifest_sha256 "f32e8700a7131a1b118f21a0f7fea5b6195dc773b722a73659e3dfaf1f3fb059"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d52aa1c04bd0e6dc8c20c1fa73513291b8488ab3e3520c6aba9853e9d8c44ede"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4fba05ee24ff3f492bee77db9cca5c3e46ab4c575dbd7521482c723d6af5e46f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83dd799bdc90605513011aefaf1e69acfe3a25ff7c35adf32dd324566e72a8a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7851524bc825005c8c56fed3736de2fa4bfb7f17ac9d2ab419ecaf2faacc0024"
    sha256 cellar: :any,                 x86_64_linux:      "e6e66dba3b7a2058953f131f767c7fe13389a568a7a7d344dc339a194e7a5e07"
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
