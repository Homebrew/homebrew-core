class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.80.2.tar.gz"
  sha256 "557dfb17622f4c23138b1d242df2bf9ad056a1140c0e3672459cf57815304241"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "e6ee2cb210d26f431a31ffc6d0ed1fc90555de07dfb6e6d670405aa8afd7444e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ba83140cc3a42e12b8654467e1486d02fac7adcc916c9a5ea99afee78f65f97"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f5f495ed849597ce457daccf9dfb2cd85b205ed037420850397d47bd6e3a693e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9730588ff3c82eac45af44ef6867bc585bd22ebf9ef6907ec2190e45981384f2"
    sha256 cellar: :any,                 arm64_linux:       "1ba6ecffed381307eb81f1464496da53347a12f1a34d878bda2398bce9415f9d"
    sha256 cellar: :any,                 x86_64_linux:      "7980982808ef17e087bcc4e3011d129d46ae802511c557afc4de1234144b162b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
