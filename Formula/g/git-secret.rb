class GitSecret < Formula
  desc "Bash-tool to store the private data inside a git repo"
  homepage "https://sobolevn.me/git-secret"
  url "https://github.com/sobolevn/git-secret/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "1cba04a59c8109389079b479c1bf5719b595e799680e10d35ce9aa091cb752af"
  license "MIT"
  head "https://github.com/sobolevn/git-secret.git", branch: "master"

  bottle do
    rebuild 2
    manifest_sha256 "f9b9ba6242df501e86bbd828d7cdc8c576387ea689c5bc54b2af027021a91cb3"
    sha256 cellar: :any_skip_relocation, all: "f33729547af7efe0eb11cfc9315bd46b0bc0a7bf736615e52dfaf417fa3d1a53"
  end

  depends_on "gawk"
  depends_on "gnupg"

  deny_network_access!

  def install
    # Keep the shell glob order consistent when concatenating scripts for an :all bottle.
    ENV["LC_ALL"] = "C"
    system "make", "build"
    system "bash", "utils/install.sh", prefix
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
      system "git", "init"
      system "git", "config", "user.email", "testing@foo.bar"
      system "git", "secret", "init"
      assert_match "testing@foo.bar added", shell_output("git secret tell -m")
      (testpath/"shh.txt").write "Top Secret"
      (testpath/".gitignore").append_lines "shh.txt"
      system "git", "secret", "add", "shh.txt"
      system "git", "secret", "hide"
      assert_path_exists testpath/"shh.txt.secret"
    ensure
      system formula_opt_bin("gnupg")/"gpgconf", "--kill", "gpg-agent"
    end
  end
end
