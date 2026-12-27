class Revive < Formula
  desc "Fast, configurable, extensible, flexible, and beautiful linter for Go"
  homepage "https://revive.run"
  url "https://github.com/mgechev/revive.git",
      tag:      "v1.18.0",
      revision: "38ff3dbe39ff492f827df85a9714237c8eb7d839"
  license "MIT"
  head "https://github.com/mgechev/revive.git", branch: "master"

  bottle do
    manifest_sha256 "d5dd6c36d019f9af831b50a9108974ec0efd713165b32c1ad87bb85f7810fe78"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "97eaa3fb3d66c3960610f7c76565afa755b933966fc63ddaeab425404eecae35"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "97eaa3fb3d66c3960610f7c76565afa755b933966fc63ddaeab425404eecae35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "97eaa3fb3d66c3960610f7c76565afa755b933966fc63ddaeab425404eecae35"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d320b5e560f24e80017691faedea023c76a785a59dec0d730c71b09c86299aaf"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "04fb1b991490f35c3992eaabb089bbf9356b9cf92431de70ad934ac72284ea97"
  end

  depends_on "go" => [:build, :test]

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/mgechev/revive/cli.commit=#{Utils.git_head}
      -X github.com/mgechev/revive/cli.date=#{time.iso8601}
      -X github.com/mgechev/revive/cli.builtBy=#{tap.user}
    ]
    ldflags << "-X github.com/mgechev/revive/cli.version=#{version}" if build.stable?

    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/revive -version")

    (testpath/"main.go").write <<~GO
      package main

      import "fmt"

      func main() {
        my_string := "Hello from Homebrew"
        fmt.Println(my_string)
      }
    GO

    system "go", "mod", "init", "brewtest"
    output = shell_output("#{bin}/revive main.go")
    assert_match "don't use underscores in Go names", output
  end
end
