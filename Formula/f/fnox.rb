class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.58.0.tar.gz"
  sha256 "2c839338fa505eaade92888c14bf6338ffa18b0cc4cd3a3437839dfe7ee0948b"
  license "MIT"
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "3227a0325afad6de43803d77dad5ee66984b903d9f40312973cfd6afb4768561"
    sha256 cellar: :any, arm64_golden_gate: "7fe3e97ec2800b7a852fe8153428e273b770dd46667ac5409a7b2a4f18427c04"
    sha256 cellar: :any, arm64_tahoe:       "45e614927c934b46d97936ef5aff9aeed7315a1843f6e58b4d53642079257069"
    sha256 cellar: :any, arm64_sequoia:     "1d91cff9df76ab508456f0b08477447ca89c686703823f3bf8f0f9d349cd0687"
    sha256 cellar: :any, arm64_linux:       "59cb98038f9e66f9e56299e329711ec25ea0a7a67eec5db3109b4c682498ac8c"
    sha256 cellar: :any, x86_64_linux:      "d87aa3b3fecf4a143939a5d96a7d55414fafd748259a515eab6a51817829c6a9"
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
