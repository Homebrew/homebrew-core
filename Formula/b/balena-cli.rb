class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-25.3.1.tgz"
  sha256 "b4f327bafe75fb74b35e7a3d6b9be57866d62b2a3da07dcdf5c6f7082beac4f7"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "2138c1a122a6ca6e738307ed79035a22012b0f5b45d3515b1d54a4b95aa46925"
    sha256 cellar: :any, arm64_golden_gate: "0cdda16d03492e6bf05838c0e846b2b42131a0a4641edaa1efacd44cbf08934e"
    sha256 cellar: :any, arm64_tahoe:       "688cb46433f59cacbde99c3449b2958c55b7d8fb2926561d3bfc3ced963147d0"
    sha256 cellar: :any, arm64_sequoia:     "0cdda16d03492e6bf05838c0e846b2b42131a0a4641edaa1efacd44cbf08934e"
    sha256 cellar: :any, arm64_linux:       "1a4fcf6e50e3176971a7e34cecde1168d8d10412160027093b22fa63e053bd22"
    sha256 cellar: :any, x86_64_linux:      "c6bbe3f159a818b3c620ac54b62c7fe5e511f041706cacf4d4e8dc7d0b6a89cb"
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
