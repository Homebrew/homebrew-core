class AwsAmplify < Formula
  desc "Build full-stack web and mobile apps in hours. Easy to start, easy to scale"
  homepage "https://aws.amazon.com/amplify/"
  url "https://registry.npmjs.org/@aws-amplify/cli-internal/-/cli-internal-14.7.0.tgz"
  sha256 "81b667a485c031cd04929d5d5407dbbe713559caaa640076a3e6a0b61f0b049b"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "1236ebc20934ce06189c421eeeaafaaf6cd67fcfc24a3af605137a0ce38c5e23"
    sha256 cellar: :any, arm64_golden_gate: "1dafff4525722b702acdffc7606b2bf8e9cd0a146c8ddd1ad8023b68182f86cc"
    sha256 cellar: :any, arm64_tahoe:       "1dafff4525722b702acdffc7606b2bf8e9cd0a146c8ddd1ad8023b68182f86cc"
    sha256 cellar: :any, arm64_sequoia:     "1dafff4525722b702acdffc7606b2bf8e9cd0a146c8ddd1ad8023b68182f86cc"
    sha256 cellar: :any, arm64_linux:       "8e1e5ec48250ce0546cf2acecc921147d215a2ef0fd64843cdcfbc0a6d968678"
    sha256 cellar: :any, x86_64_linux:      "971fbc811bbf23e402ca99123a61036bc11130a5cf7dde4d4cd5abc8e2198f3e"
  end

  depends_on "node"

  deny_network_access!

  def fetch
    system "npm", "install", *std_npm_args(prefix: Dir.mktmpdir)
  end

  def install
    system "npm", "install", "--offline", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    unless Hardware::CPU.intel?
      rm_r "#{libexec}/lib/node_modules/@aws-amplify/cli-internal/node_modules" \
           "/@aws-amplify/amplify-frontend-ios/resources/amplify-xcode"
    end

    node_modules = libexec/"lib/node_modules/@aws-amplify/cli-internal/node_modules"

    # Remove incompatible pre-built `bare-fs`/`bare-os`/`bare-url` binaries
    os = OS.kernel_name.downcase
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules.glob("bare-{buffer,fs,os,path,url}/prebuilds/*")
                .each { |dir| rm_r(dir) if dir.basename.to_s != "#{os}-#{arch}" }

    # Remove non-native libsqlite4java files
    if Hardware::CPU.intel?
      arch = if OS.mac?
        "x86_64"
      else
        "amd64"
      end
    elsif OS.mac? # apple silicon
      arch = "aarch64"
    end
    (node_modules/"amplify-dynamodb-simulator/emulator/DynamoDBLocal_lib").glob("libsqlite4java-*").each do |f|
      rm f if f.basename.to_s != "libsqlite4java-#{os}-#{arch}"
    end
    deuniversalize_machos node_modules/"fsevents/fsevents.node" if OS.mac?
  end

  test do
    require "open3"

    Open3.popen3(bin/"amplify", "status", "2>&1") do |_, stdout, _|
      assert_match "No Amplify backend project files detected within this folder.", stdout.read
    end

    assert_match version.to_s, shell_output("#{bin}/amplify version")
  end
end
