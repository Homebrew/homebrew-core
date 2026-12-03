class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-25.3.0.tgz"
  sha256 "56ba480f09f194993369d025864de2133b4893519ea607bbae816aac428396a1"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "0d2fea12b4151f25388f193901ff09fd2118b5cb21576ba695591cb2e504e1fd"
    sha256 cellar: :any, arm64_golden_gate: "226b6c12cf826d49a5a7bbea3782d0d99ee7a829e64727d7d8a559fdf798d7a5"
    sha256 cellar: :any, arm64_tahoe:       "226b6c12cf826d49a5a7bbea3782d0d99ee7a829e64727d7d8a559fdf798d7a5"
    sha256 cellar: :any, arm64_sequoia:     "226b6c12cf826d49a5a7bbea3782d0d99ee7a829e64727d7d8a559fdf798d7a5"
    sha256 cellar: :any, arm64_linux:       "4dfb25a6f949566074d0489e3e064c20a228b16d378f2996a5f3aee4e5c7f5ba"
    sha256 cellar: :any, x86_64_linux:      "9a80caec656a1fd2b76509d0ee65bfa090af1710c02a649fcd90b4cc427f5e40"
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
