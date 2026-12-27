class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.55.0.tar.gz"
  sha256 "85096848a651303cbbb2ce224068607575e190f876e6928b0492bb3a3efd1c7d"
  license "MIT"
  revision 1
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "d3fc3b1dd1f2c6a43ea03dcf286b2c14e96044308e82daa03c1e44e2241c9ab0"
    sha256 cellar: :any, arm64_golden_gate: "578b488433fae403c77db6aaa9a7f3c01a5a9a6a845dbec2a24b075592955784"
    sha256 cellar: :any, arm64_tahoe:       "0d5587af4604b171d2c584708f34f29707a9ab49495dd54529b669ac65aee437"
    sha256 cellar: :any, arm64_sequoia:     "b710f68710d6b45db48be4f470bfc6a2acae9b79952bfcfff417a43b95853f65"
    sha256 cellar: :any, arm64_linux:       "e02da75ab4098eff658e0fc48ac2d34dde9d73c48ce0ee78d08d7703f31b2dd7"
    sha256 cellar: :any, x86_64_linux:      "559c29aa6847d086f6ddca32e4592727b88c5d409fb17b7fe73f463f583a89fb"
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
