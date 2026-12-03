class Fnox < Formula
  desc "Fort Knox for your secrets - flexible secret management tool"
  homepage "https://fnox.jdx.dev/"
  url "https://github.com/jdx/fnox/archive/refs/tags/v1.51.0.tar.gz"
  sha256 "ebf321e7259fac335417ae336e19f9bdde6d5a6d982fd6e6279cf52b2526692e"
  license "MIT"
  head "https://github.com/jdx/fnox.git", branch: "main"

  bottle do
    manifest_sha256 "887a5ba8f50123113ee670055b1685ad06f5b499ffca50399796ef7b1b06183a"
    sha256 cellar: :any, arm64_golden_gate: "620259dd23e7d64c6b8c6248c8def7f70a92f567618139a4ad59f38b188398d6"
    sha256 cellar: :any, arm64_tahoe:       "7465cad6e48ed5bac386f3fb851e41539a5d3e7fa6c71b3ba7f027d934d0e98a"
    sha256 cellar: :any, arm64_sequoia:     "96ef34d33e1bbf60ceb4763606d89c9e7ab88c10bf6d142a77dfc5a93476287a"
    sha256 cellar: :any, arm64_linux:       "e261cdae1655d4301a4d28cf2545111da3b463c49b6e9bbc395806bee4052017"
    sha256 cellar: :any, x86_64_linux:      "2e9e1eb02f003c1d9248f910d094a54a1d4be159a72aa85752d66a837830586f"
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
