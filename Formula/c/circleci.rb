class Circleci < Formula
  desc "Official command-line tool for CircleCI"
  homepage "https://cli.circleci.com"
  # Updates should be pushed no more frequently than once per week.
  url "https://github.com/CircleCI-Public/circleci-cli.git",
      tag:      "v1.21.0",
      revision: "bec7a4261a5a8bf5805c57182c6823c47f263540"
  license "MIT"
  head "https://github.com/CircleCI-Public/circleci-cli.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3bc2a376321ef51767e42fc78ec97098ec4566dc4eb8afefea0107799d2f6b69"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ce9f5741c012fbb4d951387b8a02f7f3faf69018a203069a4b66dfc404d8c400"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2d1527eb9457fe94fb7d1946c87e61412871a1503f3bcd54cfd6165b6c2e0a93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11aa4c44c5c69e60086ac7aab4ce6311f194dfe8a1037b69ab314d18a7c099dc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e73b34235de603881a4c8ddd9382f68728ecb54b07d1581d5381bc4f01fa5f04"
    sha256 cellar: :any,                 x86_64_linux:      "28ddc91a8115fff7420f54501e1379fc836e2d3633dbb37d58e47cf1b4412061"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/circleci"

    generate_completions_from_executable(bin/"circleci", "completion")
    system bin/"circleci", "man", "--output", man1/"circleci.1"
  end

  test do
    ENV["DO_NOT_TRACK"] = "1"
    # assert basic script execution
    assert_match(/^circleci #{version} \(\h{12}\)$/, shell_output("#{bin}/circleci version").strip)
    (testpath/".circleci.yml").write("{version: 2.1}")
    output = shell_output("#{bin}/circleci config pack #{testpath}/.circleci.yml")
    assert_match "version: 2.1", output
  end
end
