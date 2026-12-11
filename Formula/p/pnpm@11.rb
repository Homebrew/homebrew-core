class PnpmAT11 < Formula
  desc "Fast, disk space efficient package manager"
  homepage "https://pnpm.io/"
  url "https://registry.npmjs.org/pnpm/-/pnpm-11.29.1.tgz"
  sha256 "80db3c56a93e915268e9e0f44cf98df41be811a0014bc01bbb9c1a732fc211cf"
  license "MIT"
  compatibility_version 1

  livecheck do
    url "https://registry.npmjs.org/pnpm/latest-11"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "59e590880c29255e913aaeb36b1c910f8d653f1c9eb2ecd2effe52db652494ed"
    sha256 cellar: :any,                 arm64_golden_gate: "f7502379423f21e21f4502f64243f0227e5f6ac08b25396c856d13dd7381a6d9"
    sha256 cellar: :any,                 arm64_tahoe:       "f7502379423f21e21f4502f64243f0227e5f6ac08b25396c856d13dd7381a6d9"
    sha256 cellar: :any,                 arm64_sequoia:     "f7502379423f21e21f4502f64243f0227e5f6ac08b25396c856d13dd7381a6d9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "673352c5c6b6247573eb376cf430eeb2b70c713782ccb14c8654097c3f5259b5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "673352c5c6b6247573eb376cf430eeb2b70c713782ccb14c8654097c3f5259b5"
  end

  keg_only :versioned_formula

  # https://github.com/pnpm/pnpm/blob/main/SECURITY.md
  deprecate! date: "2027-04-30", because: :unsupported
  disable! date: "2028-04-30", because: :unsupported

  depends_on "node" => [:build, :test]

  # downloads npm packages during install
  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
    bin.install_symlink bin/"pnpm" => "pnpm@11"
    bin.install_symlink bin/"pnpx" => "pnpx@11"

    generate_completions_from_executable(bin/"pnpm", "completion")

    # remove non-native architecture pre-built binaries
    (libexec/"lib/node_modules/pnpm/dist").glob("**/reflink.*.node").each do |f|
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
