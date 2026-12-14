class PnpmAT10 < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://registry.npmjs.org/pnpm/-/pnpm-10.34.10.tgz"
  sha256 "e1e379211d52c551571212c14ec5def5de6634ca3833e522088ae0ef9b796bc9"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://registry.npmjs.org/pnpm/latest-10"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "d82af5366adf1d48aa1f8cea6aba59dc548190e0e9a718886337165c179053cc"
    sha256 cellar: :any,                 arm64_golden_gate: "2b4687314cbb697c76c69819b6d801b1fdaa3e1382cd22a61c7fea0f8154ab1c"
    sha256 cellar: :any,                 arm64_tahoe:       "2b4687314cbb697c76c69819b6d801b1fdaa3e1382cd22a61c7fea0f8154ab1c"
    sha256 cellar: :any,                 arm64_sequoia:     "2b4687314cbb697c76c69819b6d801b1fdaa3e1382cd22a61c7fea0f8154ab1c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c0d74a57ab818e41d9c9acd1dd33d07efe6488c845f7ea503d5edfe9932cb53c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c0d74a57ab818e41d9c9acd1dd33d07efe6488c845f7ea503d5edfe9932cb53c"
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
