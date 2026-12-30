class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.3.7.tgz"
  sha256 "4cbcfb675727f04f6b11527e60bdf9c8d6916610725f14144da4111d4a8e9644"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "8d319e80c4cba8e7a3f1e3f5da01332dc17ceb23b7050701ea4b851ad51b2862"
    sha256 cellar: :any, arm64_golden_gate: "78189b0daddf6e7f93523f47a4f28121e56954d01c7b932e638be0765ee68d3b"
    sha256 cellar: :any, arm64_tahoe:       "78189b0daddf6e7f93523f47a4f28121e56954d01c7b932e638be0765ee68d3b"
    sha256 cellar: :any, arm64_sequoia:     "78189b0daddf6e7f93523f47a4f28121e56954d01c7b932e638be0765ee68d3b"
    sha256 cellar: :any, arm64_linux:       "c387b7054cf3f0b5cfc39088ab125ec60331ec2e54937f2657def66edbdde878"
    sha256 cellar: :any, x86_64_linux:      "25d55da14db604c7eb6b5d23bf306868b0d3553cad610403185ea2fb964d49f1"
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
