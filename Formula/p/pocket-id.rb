class PocketId < Formula
  desc "Open-source identity provider for secure user authentication"
  homepage "https://pocket-id.org"
  url "https://github.com/pocket-id/pocket-id/archive/refs/tags/v3.2.0.tar.gz"
  sha256 "ba7b5763bd16cb6a76d9dfe76d53f68fc22ab3ff2a42835397ae64550d53a579"
  license "BSD-2-Clause"
  head "https://github.com/pocket-id/pocket-id.git", branch: "main"

  bottle do
    manifest_sha256 "4b75c822d5e9feb444b26a155a53476b47fd9205ea0f44c50db679df457dc111"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "934e6cde6dcd5bbc3a56e13c680723ddb7ef834c79cce3fd7e306da62aabf1ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d44dda84d138b04ba838d0da72d534cec6e0b4fd5eda599b9a6a88b751b8211"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d0ac3689de9accc28a2be3418ef61e0d3b6331c85be836691728d468bba39632"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e62f8997002609ecfb1d1e0b20448f80a5530de5904c477e49a1b0f9b7d8de7"
    sha256 cellar: :any,                 x86_64_linux:      "ec9baf897689847243c21e6daaea579fa332315afd1a714516464d612756c807"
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
