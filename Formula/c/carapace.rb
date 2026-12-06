class Carapace < Formula
  desc "Multi-shell multi-command argument completer"
  homepage "https://carapace.sh"
  url "https://github.com/carapace-sh/carapace-bin/archive/refs/tags/v1.8.6.tar.gz"
  sha256 "0bdaf311fdabb40795a32941100d8442a63ac7a90be7a545fb2105c0c52f246d"
  license "MIT"
  head "https://github.com/carapace-sh/carapace-bin.git", branch: "master"

  bottle do
    manifest_sha256 "361e24736cd97dc2a6e13b6f4aa5d81db3de470ae38586cb70df5a72916f8811"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5bab2cd24b27e7d3a2e70a2acbceb54cf3828dc54a7eecc36917bb1685b14a02"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5bab2cd24b27e7d3a2e70a2acbceb54cf3828dc54a7eecc36917bb1685b14a02"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5bab2cd24b27e7d3a2e70a2acbceb54cf3828dc54a7eecc36917bb1685b14a02"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "16797d8e8927faa2f0dbadacc068d090d0c96f902181ed24963fb62329df9718"
    sha256 cellar: :any,                 x86_64_linux:      "d2b9a14ae30882af6299e47c40360506585008c1acf3c529416d706249a0b9fb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "generate", "./..."
    ldflags = %W[-X main.version=#{version}]
    system "go", "build", *std_go_args(ldflags:, tags: "release"), "./cmd/carapace"

    generate_completions_from_executable(bin/"carapace", "carapace")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/carapace --version 2>&1")

    system bin/"carapace", "--list"
    system bin/"carapace", "--macro", "color.HexColors"
  end
end
