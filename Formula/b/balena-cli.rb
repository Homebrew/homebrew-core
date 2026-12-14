class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.3.1.tgz"
  sha256 "fc8a9e0822a6fbb7d7bf56201bb84576452f64b68a98a7d1ca6dcfe7cb5c8ba4"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "58545f57dff58fdb47205120d15df709d6e9c633bee43e1cb4159b633bcc8e0c"
    sha256 cellar: :any, arm64_golden_gate: "392e9c49ea7a62076e17034be8ee8e7c305f14cee10b8fef69c5c3f18ec17947"
    sha256 cellar: :any, arm64_tahoe:       "392e9c49ea7a62076e17034be8ee8e7c305f14cee10b8fef69c5c3f18ec17947"
    sha256 cellar: :any, arm64_sequoia:     "392e9c49ea7a62076e17034be8ee8e7c305f14cee10b8fef69c5c3f18ec17947"
    sha256 cellar: :any, arm64_linux:       "a0780e965159b0e2520d23fff0bdbddaed93a76b3f1aa143f139ba4b779f36f1"
    sha256 cellar: :any, x86_64_linux:      "d6339bc563c2fc95a46ad96d7299193726465b69126d1ed16f088fb573a3b2c3"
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
