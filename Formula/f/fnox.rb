class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.53.0.tar.gz"
  sha256 "76e734ae2f1b2c2919ed36adfaf2dd6280f7b4d61323837bcdbee63907c8e756"
  license "MIT"
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "e23ff014122dfd96d5577531f1651eab0b5a2804b4714b2183ddaf378cad650e"
    sha256 cellar: :any, arm64_golden_gate: "9eebf28b92f69823fb663eded8aa95c11af974a8df94a77a85bcfd6550ddb74d"
    sha256 cellar: :any, arm64_tahoe:       "71cd1260484c7d5c10e91e4979f7620cea2cc4187a843c8d0cfeb5281c210710"
    sha256 cellar: :any, arm64_sequoia:     "11b913fda9513cb5189897c23a7a428768ee558b6235bad517b18cb4ce24ad03"
    sha256 cellar: :any, arm64_linux:       "9ccabc47fd35d8ad06f1be74f8caa4f166b6f71ba04c459436a99cc6b4cca6a8"
    sha256 cellar: :any, x86_64_linux:      "35abaad54b487dac57c7b12643a8c66ae64a82b8bc071dadf6f8d1da2041b112"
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
