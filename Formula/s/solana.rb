class Solana < Formula
  desc "Web-Scale Blockchain for decentralized apps and marketplaces"
  homepage "https://www.anza.xyz/"
  url "https://github.com/anza-xyz/agave/archive/refs/tags/v4.5.2.tar.gz"
  sha256 "39bf0a159058b645f56ccf100cc85cda70fff67f646f5b479a2531abe0314f0b"
  license "Apache-2.0"
  version_scheme 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c6a4e96a83115318c7a8a569346cb6ae5f333b45265e46715103d5ef55d9a797"
    sha256 cellar: :any, arm64_golden_gate: "ffb638a1fd20d496890f7cd693a7076c74ee1cc729a0d682f8b1e58e54c00fde"
    sha256 cellar: :any, arm64_tahoe:       "17e11a6bd442b9e95bcdb802d30a795623e6728858b894c7e83f8811adb8ece5"
    sha256 cellar: :any, arm64_sequoia:     "676edfa5082a7ab9b71896eb5002a0e5fbdb4401318ac00162260b3baae81bfa"
    sha256 cellar: :any, arm64_linux:       "bc92940956c6cb9b0786f1b9b84c730cf2e380a9e176def32eb2da894e6a52e2"
    sha256 cellar: :any, x86_64_linux:      "a95f37d6f491400155f34fd2dba1403cbd406a8213c9eb74e4cdf0b5a632f54a"
  end

  depends_on "llvm" => :build # for libclang
  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  uses_from_macos "bzip2"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Work around librocksdb-sys build failure with Apple libclang, "Library not loaded: @rpath/libclang.dylib"
    ENV["LIBCLANG_PATH"] = formula_opt_lib("llvm").to_s if OS.mac?

    # Use brew dependencies
    ENV["PROTOC"] = formula_opt_bin("protobuf")/"protoc"

    bins = %w[
      cli
      keygen
      stake-accounts
      tokens
      validator
      watchtower
    ]
    bins.each do |bin|
      system "cargo", "install", "--no-default-features", *std_cargo_args(path: bin)
    end

    generate_completions_from_executable(bin/"solana", "completion", shell_parameter_format: "--shell=")
    # `:pwsh` string is "pwsh" in the shell_parameter_format,
    # so we need to write the completion manually since solana expects "powershell"
    (pwsh_completion/"solana").write Utils.safe_popen_read({ "SHELL" => "pwsh" }, bin/"solana", "completion",
"--shell=powershell")
  end

  test do
    output = shell_output("#{bin}/solana-keygen new --no-bip39-passphrase --no-outfile")
    assert_match "Generating a new keypair", output
    assert_match version.to_s, shell_output("#{bin}/solana-keygen --version")
  end
end
