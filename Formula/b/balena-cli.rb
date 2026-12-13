class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.3.0.tgz"
  sha256 "128f7014ece955fe3ede15951e29d47ae066f648172dd222c673b95729220352"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "ffc4f784d6a4cf27121d74f0c6b4a0d78edd3a1186edc298e99aee5d0b3346f7"
    sha256 cellar: :any, arm64_golden_gate: "5c84aa002181629f61c92bd229e0146f58084f8bf1571b517efe7e4afb5e9f12"
    sha256 cellar: :any, arm64_tahoe:       "5c84aa002181629f61c92bd229e0146f58084f8bf1571b517efe7e4afb5e9f12"
    sha256 cellar: :any, arm64_sequoia:     "5c84aa002181629f61c92bd229e0146f58084f8bf1571b517efe7e4afb5e9f12"
    sha256 cellar: :any, arm64_linux:       "b7990d65eadf8af4e92c48fb29c50c41221d53a455d53031f937929358344cc3"
    sha256 cellar: :any, x86_64_linux:      "0569a6e67923e729fef5edcd8ce7994541d646e0de84b672741f5b19f67cb8db"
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
