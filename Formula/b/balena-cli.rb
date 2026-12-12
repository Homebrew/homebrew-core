class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.0.3.tgz"
  sha256 "80b3d1022b54bca83414d94f053e1af6ccc71cbb7d8e9958589e793d9a55a57d"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "7294d2d99fa5092432f2c8672dd1623fd536246fc084a0f29831e5303d8990e1"
    sha256 cellar: :any, arm64_golden_gate: "3b963d763e538ff20ac738efa77c5bfae79c4b87ea9c876ab2b26ce3dece0032"
    sha256 cellar: :any, arm64_tahoe:       "3b963d763e538ff20ac738efa77c5bfae79c4b87ea9c876ab2b26ce3dece0032"
    sha256 cellar: :any, arm64_sequoia:     "3b963d763e538ff20ac738efa77c5bfae79c4b87ea9c876ab2b26ce3dece0032"
    sha256 cellar: :any, arm64_linux:       "b4853c19fd95ef14b6b8391600e8595e8b96512d603884c5e338642f62556b88"
    sha256 cellar: :any, x86_64_linux:      "af643e8a362f3183b9f3710b39a933f359bb3e8f8f35f80879eb7befdf23da77"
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
