class RushParallel < Formula
  desc "Cross-platform command-line tool for executing jobs in parallel"
  homepage "https://github.com/shenwei356/rush"
  url "https://github.com/shenwei356/rush/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "1969f195dfd981f342ce3bf263263c1194ebafc46279218e3d2a8ea317a56a84"
  license "MIT"

  bottle do
    manifest_sha256 "3b2daf3a39ea420f85ab7c9d44842cd07d749e41c48de2a44f542941b65cb3a4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dd4537ea6dfd49cb5943c817d728d15630556caef6e217860701356e562340e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a93e3e7426d00a1c79b8ced53251cdedd138b4df1f0c2dac10b34568f4745cb2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f872336b9b93cea782e3da5a835d107a10612d53b0e425bb627c99a0666e64d0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "342215c7b9fca07c5a95f7f953c1fecdaa14f5798e0860fb054c043c5206a543"
    sha256 cellar: :any,                 x86_64_linux:      "d778f8078417633acb2cb683225e8ad81d1549868c59023233a087ea7b440d70"
  end

  depends_on "go" => :build

  conflicts_with "rush", because: "both install `rush` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"rush")
    generate_completions_from_executable(bin/"rush", shell_parameter_format: :cobra)
  end

  test do
    assert_equal <<~EOS, pipe_output("#{bin}/rush -k 'echo 0{}'", (1..4).to_a.join("\n"))
      01
      02
      03
      04
    EOS
  end
end
