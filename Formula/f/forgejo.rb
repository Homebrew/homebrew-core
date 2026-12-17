class Forgejo < Formula
  desc "Self-hosted lightweight software forge"
  homepage "https://forgejo.org/"
  url "https://codeberg.org/forgejo/forgejo/releases/download/v17.0.4/forgejo-src-17.0.4.tar.gz"
  sha256 "b9161e550ac0e361e318f76381d98c53cc42a051e88d64a5a3e11be805eee78c"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/forgejo/forgejo.git", branch: "forgejo"

  bottle do
    manifest_sha256 "be52786a609e8efaa386ea305ce4fb9e94b5cf4d83a0ea6bc774d1591247f948"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7e4699ba2314204f9bb61413e6fc56f787e3fad3d4efabf33ca33603d4c06aa0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "afb4e121d81b54f451f9aea079d9abe0bda527dd007a31dcdb7305f29592597c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59640a3d7492496293e369be38667dea0c42c4b8712838a70c6649ca9a729d41"
    sha256 cellar: :any,                 arm64_linux:       "8a5d42b294eb0d863fa2026601dfb9cf8dc8c155e5c0f2fa74d7df7da49a8120"
    sha256 cellar: :any,                 x86_64_linux:      "0a11b2d6c467e8a3a5379a0f84a4d04a689de563031fb83d1c2d3c1149768f48"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  uses_from_macos "sqlite"

  allow_network_access! :test

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    ENV["TAGS"] = "bindata sqlite sqlite_unlock_notify"
    system "make", "build"
    bin.install "gitea" => "forgejo"

    generate_completions_from_executable(bin/"forgejo", "completion")
    # powershell completion uses "pwsh" as the shell name
    # instead of the usual "powershell" used by generate_completions_from_executable
    (pwsh_completion/"forgejo").write Utils.safe_popen_read({ "SHELL" => "pwsh" }, bin/"forgejo",
                                                            "completion", "pwsh")
  end

  service do
    run [opt_bin/"forgejo", "web", "--work-path", var/"forgejo"]
    keep_alive true
    log_path var/"log/forgejo.log"
    error_log_path var/"log/forgejo.log"
  end

  test do
    ENV["FORGEJO_WORK_DIR"] = testpath
    port = free_port

    with_test_process(bin/"forgejo", "web", "--port", port.to_s, "--install-port", port.to_s) do
      output = shell_output("curl --silent --retry 5 --retry-connrefused http://localhost:#{port}/api/settings/api")
      assert_match "Go to default page", output

      output = shell_output("curl --silent http://localhost:#{port}/")
      assert_match "Installation - Forgejo: Beyond coding. We Forge.", output

      assert_match version.to_s, shell_output("#{bin}/forgejo -v")
    end
  end
end
