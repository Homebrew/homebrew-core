class IcpCli < Formula
  desc "Development tool for building and deploying canisters on ICP"
  homepage "https://dfinity.github.io/icp-cli/"
  url "https://github.com/dfinity/icp-cli/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "52c0033a2d7a4bcea2bb974744a3cab4867ac6a1f02d2f9d10f5d454e05b65d1"
  license "Apache-2.0"
  head "https://github.com/dfinity/icp-cli.git", branch: "main"

  bottle do
    manifest_sha256 "64375cdd34666f8badc7ae3c601bf05136b2fa2bbc3232ed10a388ad169f886a"
    sha256 cellar: :any, arm64_golden_gate: "af294982174459a8e66b481b9a4bb2fb72f2d993c9413ba0576bf7d5117a6ca4"
    sha256 cellar: :any, arm64_tahoe:       "1c84843e732006ae14491c8d6baeacb0bb59e716281028ef3f8e3fd8eacad944"
    sha256 cellar: :any, arm64_sequoia:     "a9d773caaa594c46ef8f7234c5eff8af9905d6a687b0e104a1b8ec64418ae181"
    sha256 cellar: :any, arm64_linux:       "18815a24e77480a32b16e06329db4895fb11fe3ec0e6fe6fa5c4e48362bb5631"
    sha256 cellar: :any, x86_64_linux:      "9bd7dcadac05a8bbb35c133a87a184c74fe98a2b0e0a68bd0ba6bb9aab733b31"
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
