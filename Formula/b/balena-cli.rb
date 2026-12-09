class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.0.0.tgz"
  sha256 "8ccf05cf17c6d56d4f0fd06d1c0d864b3753b977993281dc00dd8c6f5293fc76"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "c650e3809d99f6509c6407425f9e9f4ea3f4e99830d315cab97d94db4eef9310"
    sha256 cellar: :any, arm64_golden_gate: "6b2664e8bc001b9080d3448e850ede6fb4624b06725d63c40a81d85cc422792c"
    sha256 cellar: :any, arm64_tahoe:       "6b2664e8bc001b9080d3448e850ede6fb4624b06725d63c40a81d85cc422792c"
    sha256 cellar: :any, arm64_sequoia:     "6b2664e8bc001b9080d3448e850ede6fb4624b06725d63c40a81d85cc422792c"
    sha256 cellar: :any, arm64_linux:       "1f208eab98d16bdee0360ea2315f0ae3f345bf201c5f6128c94e1de627d24902"
    sha256 cellar: :any, x86_64_linux:      "8d40fb3fdfa5c7320c7f037c2722a63aa4d57d137035038cde53925b4d8e4da8"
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
