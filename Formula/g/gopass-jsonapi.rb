class GopassJsonapi < Formula
  desc "Gopass Browser Bindings"
  homepage "https://github.com/gopasspw/gopass-jsonapi"
  url "https://github.com/gopasspw/gopass-jsonapi/archive/refs/tags/v1.17.7.tar.gz"
  sha256 "8e11f00d90ef1b08227a5fc519b1cdc005051b74f3c66d9631c11e03235eb616"
  license "MIT"
  head "https://github.com/gopasspw/gopass-jsonapi.git", branch: "master"

  bottle do
    manifest_sha256 "2107f219862b852f217672e7767fdc82b262aa28e869ae52bc58a40c427796d2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "234798fe307fb65e9d8c17aef169846129369d25ffb4eaf6eda2dce75e3a04a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b9002f36c03c810c516ede56336fdf8c21c6262c11de80dd5fac005bdc3dbbf2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3b6326d62c695c57daf384071f2abc2815712c4f06618835b7391e0bbca86442"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7d0c29cd98a68ec08eafcde5c1d48eb86cd4df875bb4fd96a43ad381e5ff6f71"
    sha256 cellar: :any,                 x86_64_linux:      "32682505dbec5333d82232325509c9ea8d262f4d53ed9f6799f81bb10362d681"
  end

  depends_on "go" => :build
  depends_on "gopass"

  on_macos do
    depends_on macos: :sonoma # for SCScreenshotManager
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    (testpath/"batch.gpg").write <<~GPG
      Key-Type: RSA
      Key-Length: 2048
      Subkey-Type: RSA
      Subkey-Length: 2048
      Name-Real: Testing
      Name-Email: testing@foo.bar
      Expire-Date: 1d
      %no-protection
      %commit
    GPG

    begin
      system formula_opt_bin("gnupg")/"gpg", "--batch", "--gen-key", "batch.gpg"

      system formula_opt_bin("gopass")/"gopass", "init", "--path", testpath, "noop", "testing@foo.bar"
      system formula_opt_bin("gopass")/"gopass", "generate", "Email/other@foo.bar", "15"
    ensure
      system formula_opt_bin("gnupg")/"gpgconf", "--kill", "gpg-agent"
      system formula_opt_bin("gnupg")/"gpgconf", "--homedir", "keyrings/live",
                                                 "--kill", "gpg-agent"
    end

    assert_match(/^gopass-jsonapi version #{version}$/, shell_output("#{bin}/gopass-jsonapi --version"))

    msg = '{"type": "query", "query": "foo.bar"}'
    assert_match "Email/other@foo.bar",
      pipe_output("#{bin}/gopass-jsonapi listen", "#{[msg.length].pack("L<")}#{msg}")
  end
end
