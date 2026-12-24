class Forgejo < Formula
  desc "Self-hosted lightweight software forge"
  homepage "https://forgejo.org/"
  url "https://codeberg.org/forgejo/forgejo/releases/download/v17.0.5/forgejo-src-17.0.5.tar.gz"
  sha256 "aa6c032454423cd4d462b5e76ad019903ba0c8ef0beee242a1db1fa3df34c7aa"
  license "GPL-3.0-or-later"
  head "https://codeberg.org/forgejo/forgejo.git", branch: "forgejo"

  bottle do
    manifest_sha256 "c7cda797ff9daa8594691012748db71c6c30d7e0d1e82064fd3ae91b6ae5b8dc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f546ceeb0574966b974c3e2d956105f6a3df351fb014883fdad26c70af76d549"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b3ff2b4c1ca4dee92cef3e347e7c5cce34a9b1c93a65fd25d701413da78082a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fefffb1b573c94a3873a342c3afeba26b50758731d2f5652006a27bd3eca3616"
    sha256 cellar: :any,                 arm64_linux:       "a4ccbd984ce8957af4421a13f6d893f116ca9d63f95613388d23ecae9ac2f089"
    sha256 cellar: :any,                 x86_64_linux:      "c613b1be73657147fb844ffe50e8e6c2544f9caa9bfcfe802bb342fd0f98b948"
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
