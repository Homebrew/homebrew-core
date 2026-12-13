class Solana < Formula
  desc "Web-Scale Blockchain for decentralized apps and marketplaces"
  homepage "https://www.anza.xyz/"
  url "https://github.com/anza-xyz/agave/archive/refs/tags/v4.5.0.tar.gz"
  sha256 "bb8ff00a9cc702dac30d3bad968624257a15adfd4e0bd40907900bc6300d75d6"
  license "Apache-2.0"
  version_scheme 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "321c2c2999b1710e02ca9eed7690ea9580de72728c5deef48eb241a5f1c53be4"
    sha256 cellar: :any, arm64_golden_gate: "06a3c129812849b0c1f40fe7936a36e1ce7bca642357b905d2602ec5325749f4"
    sha256 cellar: :any, arm64_tahoe:       "8c98c316fd9d0b843895dd891282eabb366e52d65b162510ed7e9357d9a4c72f"
    sha256 cellar: :any, arm64_sequoia:     "220821e67ce757f62669c623d7cab634ba70af0f2507e61351cc77e2e2d2e56e"
    sha256 cellar: :any, arm64_linux:       "ef78785cd17abbf263375c6b83d0a8d726d1fe4f167948a9665647cee326813f"
    sha256 cellar: :any, x86_64_linux:      "7f8bb94e40a467a0218d929162cbbceffbe67757a006765be840d24b3da5bf0e"
  end

  depends_on "llvm" => :build # for libclang
  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  uses_from_macos "bzip2"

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
    bins_dcou = %w[
      ledger-tool
    ]
    (bins + bins_dcou).each do |bin|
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
