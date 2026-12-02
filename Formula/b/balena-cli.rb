class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-25.2.46.tgz"
  sha256 "225e3e16ec21b74df355594f8eaa531d2571022b5cb14f9f24ca34caf2650842"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "526f61aa9d2478040c31ba3cceac3894bac0bf48a1878c05742ce4480e97351c"
    sha256 cellar: :any, arm64_golden_gate: "00baa3a4d9c85e1bce920d1f588b4eab81adbc9d9dea790b232495499c7e1390"
    sha256 cellar: :any, arm64_tahoe:       "00baa3a4d9c85e1bce920d1f588b4eab81adbc9d9dea790b232495499c7e1390"
    sha256 cellar: :any, arm64_sequoia:     "00baa3a4d9c85e1bce920d1f588b4eab81adbc9d9dea790b232495499c7e1390"
    sha256 cellar: :any, arm64_linux:       "f15c3213179951d4079be479085a0192d20788295df7aee860b28607a4bf35b0"
    sha256 cellar: :any, x86_64_linux:      "6569d5c5ec478b7b468b29fce451b50f993b7dddcef682667129fadaa9ed8687"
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
