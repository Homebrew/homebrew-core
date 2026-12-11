class Varlock < Formula
  desc "Add declarative schema to .env files using @env-spec decorator comments"
  homepage "https://varlock.dev"
  url "https://registry.npmjs.org/varlock/-/varlock-1.26.0.tgz"
  sha256 "c2ff2f6af38ad28dc1074e4cc7bce43cf3c7a3a90c9e4c414907179a6723ba83"
  license "MIT"

  bottle do
    manifest_sha256 "4b852300701ff3cbf595a0d09ff6d81e97ea55f64831ccdcdc950cdb174bcf39"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e8891f5be389ecb07a0bfcc1823166ee6cfc7c1dcd3cf847bccb68b61411743a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e8891f5be389ecb07a0bfcc1823166ee6cfc7c1dcd3cf847bccb68b61411743a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e8891f5be389ecb07a0bfcc1823166ee6cfc7c1dcd3cf847bccb68b61411743a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d205174363ae5c8745ba0f4374d1385875960caebff62203fe144fce7629b339"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "329b332e2fdbcc09dbf5d1626bd57e56508a88bf7b2c2a7351c9bf833ec98e94"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    mac_bin = "VarlockEnclave.app/Contents/MacOS/varlock-local-encrypt"
    libexec.glob("lib/node_modules/varlock/node_modules/@varlock/native-helper-*").each do |dir|
      platform = dir.basename.to_s.delete_prefix("native-helper-")
      rm_r(dir) if OS.linux? && platform != "linux-#{arch}"
      deuniversalize_machos dir/mac_bin if OS.mac? && platform == "darwin"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/varlock --version")

    (testpath/".env.schema").write <<~TEXT
      # This is the header, and may contain root decorators
      # @envFlag=APP_ENV
      # @defaultSensitive=false @defaultRequired=false
      # @generateTypes(lang=ts, path=env.d.ts)
      # ---

      # This is a config item comment block and may contain decorators which affect only the item
      # @required @type=enum(dev, test, staging, prod)
      APP_ENV=dev
    TEXT

    assert_match "dev", shell_output("#{bin}/varlock load 2>&1")
  end
end
