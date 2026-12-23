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
    manifest_sha256 "739052053a2c24d3c616f60cae10063b88d1eb1b4e5300457b2b648ccb5a8fc3"
    sha256 cellar: :any, arm64_golden_gate: "e65eb8231134dda83e09548961fa605eb502e3ccd19699f115b673aa7fdd1091"
    sha256 cellar: :any, arm64_tahoe:       "a3b2488d630fff21e5e898c3063b32576e0931b5c4c8fa3279b6a7597232ad41"
    sha256 cellar: :any, arm64_sequoia:     "8547d5eb0f98387ebbf1ac1a07a46b258db0b47b14a9fb792d01c578b6c23ea3"
    sha256 cellar: :any, arm64_linux:       "4a17e532a8de51cc9b5ef28fce0275cba12986b33cd41c10c1fcb908a9dacc57"
    sha256 cellar: :any, x86_64_linux:      "6a5f4a4d65fccd814a2f01c727aa85d7af1dd876b39f9783743294d870fa7ad1"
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
