class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.57.0.tar.gz"
  sha256 "23f370e5e3d4a48b239e5d45552de0996e8821f60f1a264436f4d5de9536b2b2"
  license "MIT"
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "ee36eadce16fcde97f04fb9420b7d91bb5b3dc805d10ec933915bc7338e91a8c"
    sha256 cellar: :any, arm64_golden_gate: "bd1eb313a6bccb14b914f3fab96c9b521958394a740e0ad34a123d1e4745a919"
    sha256 cellar: :any, arm64_tahoe:       "9807caf94ea08984c87464f933de1668bd446b5fec53add898eeb760a390278c"
    sha256 cellar: :any, arm64_sequoia:     "dc98c10f5f95ebf7d1d12ef530b7921d5271b2cef23427f3dcb169c2b42aad8b"
    sha256 cellar: :any, arm64_linux:       "a85ad268f6d2bab0580a26b48ef51f2419a36974a7dbc2623f4d8ef97d5f3941"
    sha256 cellar: :any, x86_64_linux:      "836e65e686b059f783d4e0bcdb9faa001d409744802847c25c938b57772ab738"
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
