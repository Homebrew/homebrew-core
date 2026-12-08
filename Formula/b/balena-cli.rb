class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-25.3.3.tgz"
  sha256 "07330edaccfae30024211bba4f9b1a49751fef6e1e9f6d3fe6d9a50f9d731c1d"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "70b80e0d1398b3a02651018881b0f58dbbefbdcd6eaa578317390329e3bc04de"
    sha256 cellar: :any, arm64_golden_gate: "28eb2ed0edcc4366a605af263a1479329239d0cc1214faad92ea8c504766ae87"
    sha256 cellar: :any, arm64_tahoe:       "b8f93711532f87dd562953596fd227719ef6fd2b36c2b36d39000e913bd4a109"
    sha256 cellar: :any, arm64_sequoia:     "b8f93711532f87dd562953596fd227719ef6fd2b36c2b36d39000e913bd4a109"
    sha256 cellar: :any, arm64_linux:       "46775d07829266813d80dc7c6281a0b2941a21d8bd0b8234c9b2f6c6db241d5e"
    sha256 cellar: :any, x86_64_linux:      "9e7487d0c30a7a9fc5703d146bda9c2b5c738ef0a586c1843fa90191d3f18272"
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
