class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.0.2.tgz"
  sha256 "69052ae2a2c412c03d72eb34d8bc16aa6780c490e159bea019cbf989beaeb084"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "9933fbbd0a16cf26206669903583ddc5b781221851cc3bc8bb13e979fb2d4dda"
    sha256 cellar: :any, arm64_golden_gate: "c923f2dd0343fcdd165499847fc8552e274d5ec81e63f74479a2def4b01ece12"
    sha256 cellar: :any, arm64_tahoe:       "61e9ae4d8628c23ed9a317f86ad188f0e57b2cb39e36a3c4e2532bdb584f2776"
    sha256 cellar: :any, arm64_sequoia:     "c923f2dd0343fcdd165499847fc8552e274d5ec81e63f74479a2def4b01ece12"
    sha256 cellar: :any, arm64_linux:       "428d6feba592e975d3e79d699f011e0339a3eb0db75ac3f2acaa5d6569ae98e5"
    sha256 cellar: :any, x86_64_linux:      "3274b3b93857cdacb419c41e803487f5751795cb9ee62937220d89f024ab4ab9"
  end

  depends_on "go" => :build
  depends_on "node"

  on_linux do
    depends_on "libusb"
    depends_on "systemd" # for libudev
    depends_on "xz" # for liblzma
  end

  deny_network_access!

  def fetch
    Dir.mktmpdir do |tmpdir|
      system "npm", "install", *std_npm_args(prefix: tmpdir)
      compose_parser = "#{tmpdir}/lib/node_modules/balena-cli/node_modules/@balena/compose-parser/lib"
      system "go", "mod", "download", "-C", compose_parser
    end
  end

  def install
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
