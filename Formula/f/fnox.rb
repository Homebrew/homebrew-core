class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.55.0.tar.gz"
  sha256 "85096848a651303cbbb2ce224068607575e190f876e6928b0492bb3a3efd1c7d"
  license "MIT"
  revision 1
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "d2e06a5835487842e6836ae2dea9b76f5993433aae085083c59b53b4b7ec9203"
    sha256 cellar: :any, arm64_golden_gate: "47827252a3725345284589ee437a13c846113c615707eb3283c2b72b6b9b38df"
    sha256 cellar: :any, arm64_tahoe:       "9398f20d4cf5f163b152d48054ff8d85738a8d6a1a77f5d23f7f76f290aa5404"
    sha256 cellar: :any, arm64_sequoia:     "417757e7c30383dfe74baa4a83a18d283fd8aff02899f85c83a64dfe64b8a248"
    sha256 cellar: :any, arm64_linux:       "dd51772221a56433dc3036db245cbf7c5859e8e91d932abe9de401b1c2459fb0"
    sha256 cellar: :any, x86_64_linux:      "6225aff5ac4db6dd6a83e8d332ccdca533824a4e306764d0c0a45e337e2bdc78"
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
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    ENV["OPENSSL_NO_VENDOR"] = "1"
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    if OS.linux?
      ENV["AWS_LC_SYS_SYSTEM_DIR"] = dep("aws-lc").opt_prefix
      # Avoid linking OpenSSL as its symbols conflict with `aws-lc`
      ENV["OPENSSL_LIBS"] = ""
    end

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

    if OS.linux?
      require "utils/linkage"
      libcrypto = dep("openssl").opt_lib/shared_library("libcrypto")
      refute Utils.binary_linked_to_library?(bin/"fnox", libcrypto), "Unwanted linkage to OpenSSL!"
    end
  end
end
