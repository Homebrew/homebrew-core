class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.3.3.tgz"
  sha256 "106ce2c0e45453e51e779e424749f056a0c8e4361f69ba3d993fc97bfd68a958"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "c02925f49e99d01f5356dca8ebcddb1acd063b60714877ba4ca12a8ff4e7518c"
    sha256 cellar: :any, arm64_golden_gate: "46e97208eabba643ca3c2a745d9e4dc8e16ddc44907beb9bd3158f5fb94de260"
    sha256 cellar: :any, arm64_tahoe:       "6d9371eb1e73cb94a54f3f9f39824d6ca2a654a0e04bbfb3e269e09dd2738521"
    sha256 cellar: :any, arm64_sequoia:     "6d9371eb1e73cb94a54f3f9f39824d6ca2a654a0e04bbfb3e269e09dd2738521"
    sha256 cellar: :any, arm64_linux:       "ace15622b6e64436ad5e6800bbc9a6512b4499e40ee7da07dfba65872d187065"
    sha256 cellar: :any, x86_64_linux:      "9def6a365a9be3df6dd7fabd53d985cb73996fc26d25b9e42a6a6f529cc8dcf1"
  end

  depends_on "go" => :build
  depends_on "node"

  on_linux do
    depends_on "libusb"
    depends_on "systemd" # for libudev
    depends_on "xz" # for liblzma
  end

  allow_network_access! :build

  def install
    ENV.deparallelize

    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Build dependency @balena/compose-parser from vendored Go source
    compose_parser = libexec/"lib/node_modules/balena-cli/node_modules/@balena/compose-parser"
    cd compose_parser do
      ENV["CGO_ENABLED"] = "0"
      system "go", "build", "-C", "lib", *std_go_args(output: "../bin/balena-compose-parser")
    end

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    modules = %w[
      bare-buffer
      bare-fs
      bare-os
      bare-path
      bare-url
      bcrypt
      lzma-native
      mountutils
      xxhash-addon
    ]
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/balena-cli/node_modules"
    node_modules.glob("{#{modules.join(",")}}/prebuilds/*")
                .each do |dir|
                  if dir.basename.to_s == "#{os}-#{arch}"
                    dir.glob("*.musl.node").each(&:unlink) if OS.linux?
                  else
                    rm_r(dir)
                  end
                end

    rm_r(node_modules/"usb") if OS.linux?

    # Replace universal binaries with native slices
    deuniversalize_machos
  end

  test do
    assert_match "Logging in to balena-cloud.com",
      shell_output("#{bin}/balena login --credentials --email johndoe@gmail.com --password secret 2>/dev/null", 1)
  end
end
