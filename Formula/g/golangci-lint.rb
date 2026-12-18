class GolangciLint < Formula
  desc "Fast linters runner for Go"
  homepage "https://golangci-lint.run/"
  url "https://github.com/golangci/golangci-lint.git",
      tag:      "v2.16.0",
      revision: "4142a21e995c290ebc506d2009f7d12be660f01d"
  license "GPL-3.0-only"
  revision 1
  head "https://github.com/golangci/golangci-lint.git", branch: "main"

  bottle do
    manifest_sha256 "ed1d3f9bfc27399e562840d23b7a7c7956bd55f92d1962fa54f4063db2841007"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d2c9d9eafb8048c72c3e33dba4de9023febe2c6f2631ba775932d9b1e5f6be11"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1373dafb14718bbdd2b1311b1c20cfa6aa7433abff9eaf0984279cbf90371336"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ea7d79d5b875f85be7e373ef44fbede8956602ec7c9fb7300d9d0fd8c161791"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd58865c9a481c3acb737d04023cbe942f4952691a73565d186002b0d79bb7aa"
    sha256 cellar: :any,                 x86_64_linux:      "d10fab7b6d9238a5e0e884c5ef5f2b43799fcda11efe5cc899002d9ec287a17e"
  end

  depends_on "go"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{Utils.git_short_head(length: 7)}
      -X main.date=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/golangci-lint"

    generate_completions_from_executable(bin/"golangci-lint", shell_parameter_format: :cobra)
  end

  test do
    str_version = shell_output("#{bin}/golangci-lint --version")
    assert_match(/golangci-lint has version #{version} built with go(.*) from/, str_version)

    str_help = shell_output("#{bin}/golangci-lint --help")
    str_default = shell_output(bin/"golangci-lint")
    assert_equal str_default, str_help
    assert_match "Usage:", str_help
    assert_match "Available Commands:", str_help

    (testpath/"try.go").write <<~GO
      package try

      func add(nums ...int) (res int) {
        for _, n := range nums {
          res += n
        }
        clear(nums)
        return
      }
    GO

    args = %w[
      --color=never
      --default=none
      --issues-exit-code=0
      --output.text.print-issued-lines=false
      --enable=unused
    ].join(" ")

    ok_test = shell_output("#{bin}/golangci-lint run #{args} #{testpath}/try.go")
    expected_message = "try.go:3:6: func add is unused (unused)"
    assert_match expected_message, ok_test
  end
end
