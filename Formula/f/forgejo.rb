class Forgejo < Formula
  desc "Self-hosted lightweight software forge"
  homepage "https://forgejo.org/"
  url "https://codeberg.org/forgejo/forgejo/releases/download/v17.0.4/forgejo-src-17.0.4.tar.gz"
  sha256 "b9161e550ac0e361e318f76381d98c53cc42a051e88d64a5a3e11be805eee78c"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/forgejo/forgejo.git", branch: "forgejo"

  bottle do
    manifest_sha256 "ac42ea83d4424ff8601f4d1b2e3bab61356a57f7799445b8d2d980f6877ded98"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7874dff18c9030f4f1b333281719860789f06fe4005b868b466b58a6d8aba61f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6abf78fbd71ac33b739e2f0838d11b3a91eac036224adf5af3bca81e91a3b6c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "84f5e0a2210ce9a24861a279c26dea8265928a3cbb9ddab5957e220c4fb657f2"
    sha256 cellar: :any,                 arm64_linux:       "6a74946c0b1601b5f8b86f5817442f824f5a91da6391e31736c52d1ddba6b91a"
    sha256 cellar: :any,                 x86_64_linux:      "d8c6bcab72164f39b282d579c6775ee9af3f431c2cb5461f48d55b8bc5fe8266"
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
