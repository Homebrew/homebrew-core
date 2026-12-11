class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.52.0.tar.gz"
  sha256 "bb922291f9251b915623d51b8b147ff18e238aceda4466be3a5f7ea496344891"
  license "MIT"
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "33ac10a372bebd01147e166231156bb0ea005e37e8e06e0d8fa35c865187e7d5"
    sha256 cellar: :any, arm64_golden_gate: "f4f6c847cc844f30ee273c92792e3587143dc202f5c6699eb36a208c3bfbf7a1"
    sha256 cellar: :any, arm64_tahoe:       "a786538fe77d7bd421fb64555e62d9c594b45ad8974e837fc6aa58f2a380de43"
    sha256 cellar: :any, arm64_sequoia:     "d10b59197cb8e8991a32e77437704856c2f095774de93981ae3f1dda13df136e"
    sha256 cellar: :any, arm64_linux:       "defc6daa29e79237112557c1a10edfe504d6ca271559bdf49c7d104dfce6c889"
    sha256 cellar: :any, x86_64_linux:      "840b7418a7171cba9b677ccb0c4f86d35631eeffc7f53d8028cfa4b6e4201ac4"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "age" => :test
  depends_on "openssl@4"
  depends_on "sqlcipher"
  depends_on "usage"

  on_macos do
    depends_on "node" => :build # Touch ID approval UI header generation
  end

  on_linux do
    depends_on "aws-lc"
    depends_on "systemd" # libudev
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["AWS_LC_SYS_USE_SYSTEM"] = "1" if OS.linux?
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    ENV["OPENSSL_NO_VENDOR"] = "1"
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.mac?

    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"fnox", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fnox --version")

    # `age` 1.4.0 has switched to generating post-quantum keys by default,
    # but as of version 1.51.0, `fnox` does not support them yet.
    # https://github.com/jdx/fnox/discussions/248
    test_key = shell_output("age-keygen --pq=false")
    test_key_line = test_key.lines.grep(/^# public key:/).first.sub(/^# public key: /, "").strip
    secret_key_line = test_key.lines.grep(/^AGE-SECRET-KEY-/).first.strip

    (testpath/"fnox.toml").write <<~TOML
      [providers]
      age = { type = "age", recipients = ["#{test_key_line}"] }
    TOML

    ENV["FNOX_AGE_KEY"] = secret_key_line
    system bin/"fnox", "set", "TEST_SECRET", "test-secret-value", "--provider", "age"
    assert_match "TEST_SECRET", shell_output("#{bin}/fnox list")
    assert_match "test-secret-value", shell_output("#{bin}/fnox get TEST_SECRET")
  end
end
