class IcpCli < Formula
  desc "Development tool for building and deploying canisters on ICP"
  homepage "https://dfinity.github.io/icp-cli/"
  url "https://github.com/dfinity/icp-cli/archive/refs/tags/v1.11.0.tar.gz"
  sha256 "699d9c7ad904e098ef47ce535849c513df785542ff9a85225f8a8fc7000b7fd7"
  license "Apache-2.0"
  head "https://github.com/dfinity/icp-cli.git", branch: "main"

  bottle do
    manifest_sha256 "38784351508fcbcfcd2516124c77c13ef3c0f528a09be93b11a70b91714bf0cd"
    sha256 cellar: :any, arm64_golden_gate: "a6d3f7fafed03d06b36e2e9437a8f43d69f55cb5cd2dc701e81f0c4ac3c90cc8"
    sha256 cellar: :any, arm64_tahoe:       "c8dfa2d7a8937d5f8b863c7f3a8f8ee29f10390923832f9c01b1629592b06dfc"
    sha256 cellar: :any, arm64_sequoia:     "1d08f7d9e48aaa9b0f1facb5071895cd2c3fecd93d4c5d7f0253ad8d06812f08"
    sha256 cellar: :any, arm64_linux:       "797181da7c68b09fab36356d77843ba10b7d536729dfc26586ba9be91b96bcde"
    sha256 cellar: :any, x86_64_linux:      "e0284ead1105a66e290e2314a7e99247bfd4763b20ab5c30e46e0333a2f865a1"
  end

  depends_on "lld" => :build # for `wasm-ld`
  depends_on "rust" => :build
  depends_on "rust-wasm" => :build
  depends_on "ic-wasm"
  depends_on "openssl@4"

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
    depends_on "zlib-ng-compat"
  end

  resource "candid_ui" do
    url "https://github.com/dfinity/candid/releases/download/2025-12-10/candid_ui.wasm"
    version "2025-12-10"
    sha256 "359e217aed87044d24155df974fb4501dec02f676b9651f040a8dfe1ac0c9ed1"

    livecheck do
      url "https://raw.githubusercontent.com/dfinity/icp-cli/refs/tags/v#{LATEST_VERSION}/crates/icp-cli/artifacts/source.json"
      regex(/(\d+(:?[._-]\d+)*)/)
      strategy :json do |json, regex|
        matches = json.dig("candid_ui", "url")&.match(regex)
        matches[1]
      end
    end
  end

  resource "proxy" do
    url "https://github.com/dfinity/proxy-canister/releases/download/v0.1.0-beta.1/proxy.wasm"
    version "0.1.0-beta.1"
    sha256 "9e5abf27930b06df7f50c4baa1ec71b7e53408cb81849054fc51a1825eb6c5a4"

    livecheck do
      url "https://raw.githubusercontent.com/dfinity/icp-cli/refs/tags/v#{LATEST_VERSION}/crates/icp-cli/artifacts/source.json"
      regex(/(\d+(:?[._-]\d+)*(:?[._-]beta[._-]\d+)?)/)
      strategy :json do |json, regex|
        matches = json.dig("proxy", "url")&.match(regex)
        matches[1]
      end
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    cd "crates/icp-cli/recover-cycles-canister" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    ENV["ICP_CLI_BUILD_DIST"] = "homebrew-core"
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix
    ENV["CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_LINKER"] = "wasm-ld"
    ENV.append_to_rustflags "--sysroot #{HOMEBREW_PREFIX}"

    # See https://github.com/dfinity/icp-cli/blob/main/crates/icp-cli/build.rs
    # and https://github.com/dfinity/icp-cli/blob/main/crates/icp-cli/artifacts/mod.rs
    artifact_dir = buildpath/"target/icp-cli-artifact-cache"
    resources.each { |r| artifact_dir.install r }
    artifact_dir.children.each { |file| mv file, file.sub_ext(".bin") }

    system "cargo", "install", *std_cargo_args(path: "crates/icp-cli")
    generate_completions_from_executable(bin/"icp", shell_parameter_format: :clap)
  end

  test do
    output = shell_output("#{bin}/icp identity new alice --storage plaintext")
    assert_match "Your seed phrase", output
  end
end
