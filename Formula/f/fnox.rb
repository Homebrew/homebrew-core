class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.56.0.tar.gz"
  sha256 "2f911338ef60ca9b64e714652fc4ba11a19ad434cd9e6967e55d7ed2f36777f3"
  license "MIT"
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "0b23d5a52ef3d3a6cb1ee63e231463adac7f581ebf1cd4b3ab7d28a652135c28"
    sha256 cellar: :any, arm64_golden_gate: "005c0347107373e11c65e28afa2bc27694c64e97d7d5c90e2555f865cd8bb426"
    sha256 cellar: :any, arm64_tahoe:       "2f8992b9be729e5e017d5e6101642b0d43fa2b080ae93255adad15c402941dcb"
    sha256 cellar: :any, arm64_sequoia:     "ff4743f9c0fa9fb792cee7afe701ee7a8e4393564731c2acb0c6820f949b3247"
    sha256 cellar: :any, arm64_linux:       "62635d15882b01103eaf133e15ff554d0257b1072a19ab4e37e61c7dd22f071c"
    sha256 cellar: :any, x86_64_linux:      "f80f1f19cc0f1fc3dbbfc228b65c38e466f4dd504153dca80a5ad998b641ec11"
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
