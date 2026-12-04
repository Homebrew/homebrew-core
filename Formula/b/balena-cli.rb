class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-25.3.2.tgz"
  sha256 "6b1d1d4f2ab5f14c413ebe1355a06be289fce0893cbfc8edea7b0dae51c040d5"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "63d4be37e2a7b7edbbb4d2b7dd14f3a58ee24d60c8e1ece2c49129bf785bfd16"
    sha256 cellar: :any, arm64_golden_gate: "1b522642dcdb8dd143234e91a519b586634d86656c7a07e3b5a4a94d89193b04"
    sha256 cellar: :any, arm64_tahoe:       "1b522642dcdb8dd143234e91a519b586634d86656c7a07e3b5a4a94d89193b04"
    sha256 cellar: :any, arm64_sequoia:     "1b522642dcdb8dd143234e91a519b586634d86656c7a07e3b5a4a94d89193b04"
    sha256 cellar: :any, arm64_linux:       "22d5e583ea0ca6532d5ca1e86ac22457d938b4cf873d635a1f6bf87e5aae0946"
    sha256 cellar: :any, x86_64_linux:      "d25f9bb30e2c682148c7b927b5f84d5d67c346c0256125577158cd0e4f3c8d9c"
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
