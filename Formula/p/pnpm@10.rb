class PnpmAT10 < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://registry.npmjs.org/pnpm/-/pnpm-10.34.11.tgz"
  sha256 "e7971f0cd4bedfe1f481d2ed9653b63c812de100422277ecc81b012af3e11797"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://registry.npmjs.org/pnpm/latest-10"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "e23e2e76e9d8310f2eccedbabaf72c86bafe989e2d8e7a28d6c3e93ca66ec2a6"
    sha256 cellar: :any,                 arm64_golden_gate: "fccc15f136492733e74d396725943a48f14f8933d47e45cd57d84654a0063441"
    sha256 cellar: :any,                 arm64_tahoe:       "fccc15f136492733e74d396725943a48f14f8933d47e45cd57d84654a0063441"
    sha256 cellar: :any,                 arm64_sequoia:     "fccc15f136492733e74d396725943a48f14f8933d47e45cd57d84654a0063441"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f6fe22c2679ba54484d7d2ac9a9c5e4b07ba5ca296f269fc7e58c2966ece1549"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f6fe22c2679ba54484d7d2ac9a9c5e4b07ba5ca296f269fc7e58c2966ece1549"
  end

  keg_only :versioned_formula

  # https://github.com/pnpm/pnpm/blob/main/SECURITY.md
  deprecate! date: "2027-04-30", because: :unsupported
  disable! date: "2028-04-30", because: :unsupported

  depends_on "node" => [:build, :test]

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
    bin.install_symlink bin/"pnpm" => "pnpm@10"
    bin.install_symlink bin/"pnpx" => "pnpx@10"

    generate_completions_from_executable(bin/"pnpm", "completion")

    # remove non-native architecture pre-built binaries
    (libexec/"lib/node_modules/pnpm/dist").glob("reflink.*.node").each do |f|
      next if f.arch == Hardware::CPU.arch

      rm f
    end
  end

  def caveats
    <<~EOS
      pnpm requires a Node installation to function. You can install one with:
        brew install node
    EOS
  end

  test do
    system bin/"pnpm", "init"
    assert_path_exists testpath/"package.json", "package.json must exist"
  end
end
