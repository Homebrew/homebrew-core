class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.54.0.tar.gz"
  sha256 "1a06460eab9f7fae8306dc0cbe526e7699b81302a78f9e06c44934cffce1af9f"
  license "MIT"
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "923b26cfb4423bcd8418bbee25eea3fc2c55cd5a9d9bd0f47fb7d47e4c211df6"
    sha256 cellar: :any, arm64_golden_gate: "97788c45c8e7b2dad5ee3f0fd15749d904155140f26b590d88a657635525cb94"
    sha256 cellar: :any, arm64_tahoe:       "55507b2eeb05dd8c02e0086864330cbea9ca72c5d405ba89072c891d206d7bfb"
    sha256 cellar: :any, arm64_sequoia:     "983ebb50f397870ae00f16b18775452d22a653b6d28e64c0652dfe869f0f0b7b"
    sha256 cellar: :any, arm64_linux:       "dde71ef9741767d9530e215e902f3c9b74029dccd080575c264229814f263961"
    sha256 cellar: :any, x86_64_linux:      "d49748d46543b4b6596bc3c818ac373c6df015d80e675d412903239460fa6332"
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
