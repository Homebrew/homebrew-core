class MailtrapLocal < Formula
  desc "Local email sandbox with SMTP server, web UI, and JSON API"
  homepage "https://github.com/mailtrap/mailtrap-local"
  url "https://github.com/mailtrap/mailtrap-local/archive/refs/tags/v0.5.2.tar.gz"
  sha256 "aff423fc82349d7fa92b0a50a77a20edfe7bbc650743855bb8c06344a298e9b0"
  license "MIT"

  bottle do
    manifest_sha256 "4fbc44857bafa3f5ab2b51395684c70cfe1d4d89036a3ef7f8aeb8b197724b5f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f99e75cf07981d5b6ef78a0dcd119e1986cdbb65a605f025f9d57cfc8c85f89"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f99e75cf07981d5b6ef78a0dcd119e1986cdbb65a605f025f9d57cfc8c85f89"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f99e75cf07981d5b6ef78a0dcd119e1986cdbb65a605f025f9d57cfc8c85f89"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0627cda8a54efbeecc90b6880eca14f75d37cb65746df91f94f5dc3e233ef59d"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b0d61f7acbc76e5aa12648e49b86aa45e0f307a9df16d14ca46f3ebb22dd7f89"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  allow_network_access! :test

  def fetch
    cd "frontend" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
    system "go", "mod", "download"
  end

  def install
    cd "frontend" do
      system "npm", "run", "build"
    end

    rm_r "cmd/mailtrap-local/dist"
    mv "frontend/dist", "cmd/mailtrap-local/dist"

    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/mailtrap-local"
    bin.install_symlink "mailtrap-local" => "mailtrap-sendmail"
  end

  service do
    run [opt_bin/"mailtrap-local", "--db", var/"mailtrap-local/db.sqlite3"]
    keep_alive true
    log_path var/"log/mailtrap-local.log"
    error_log_path var/"log/mailtrap-local.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mailtrap-local --version")

    http_port = free_port
    smtp_port = free_port
    with_test_process(bin/"mailtrap-local", "--http-listen", "127.0.0.1:#{http_port}",
                      "--smtp-listen", "127.0.0.1:#{smtp_port}",
                      "--db", testpath/"mailtrap-local.sqlite3") do
      api = "http://127.0.0.1:#{http_port}/api/v1"
      assert_match "openapi:", shell_output("curl -s --retry 10 --retry-connrefused #{api}/openapi.yaml")

      ENV["MAILTRAP_LOCAL_SMTP_ADDR"] = "127.0.0.1:#{smtp_port}"
      pipe_output("#{bin}/mailtrap-sendmail -t", <<~EOS, 0)
        From: brew@example.com
        To: test@example.com
        Subject: Homebrew test

        Hello from Homebrew
      EOS
      assert_match "Homebrew test", shell_output("curl -s #{api}/messages")
    end
  end
end
