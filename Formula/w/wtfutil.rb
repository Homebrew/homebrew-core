class Wtfutil < Formula
  desc "Personal information dashboard for your terminal"
  homepage "https://wtfutil.com"
  url "https://github.com/wtfutil/wtf/archive/refs/tags/v0.51.1.tar.gz"
  sha256 "d06cf62027b2f213d9f666ca11edf1d4b298a379f0a6790fbfd0a8c32162d3d2"
  license "MPL-2.0"
  head "https://github.com/wtfutil/wtf.git", branch: "trunk"

  bottle do
    manifest_sha256 "84181a77889f80d56ff7e9c7ace33477240cf4f67578f118f892b599847ba9cb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "760f4e20cdab02487cebb7f3e2beb671d988d132ff77cd2bf626f482417198ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "94f6737d867324df357b812cd221b6dea284710352a840fb7e5459b2cac395d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fead1bff75d0c08872051477d94b3bf6370e6496b97b0906a0204cbfb26287f6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea2e074dbec296e56fd465d454609f8fa47b8ae50ac28a101310de2f16d93dc5"
    sha256 cellar: :any,                 x86_64_linux:      "9bf1cfe93930e33bcad10145493a1ef50256bb6b9f899f6ca2b6784d679071a6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    testconfig = testpath/"config.yml"
    testconfig.write <<~YAML
      wtf:
        colors:
          background: "red"
          border:
            focusable: "darkslateblue"
            focused: "orange"
            normal: "gray"
          checked: "gray"
          highlight:
            fore: "black"
            back: "green"
          text: "white"
          title: "white"
        grid:
          # How _wide_ the columns are, in terminal characters. In this case we have
          # six columns, each of which are 35 characters wide
          columns: [35, 35, 35, 35, 35, 35]

          # How _high_ the rows are, in terminal lines. In this case we have five rows
          # that support ten line of text, one of three lines, and one of four
          rows: [10, 10, 10, 10, 10, 3, 4]
        navigation:
          shortcuts: true
        openFileUtil: "open"
        sigils:
          checkbox:
            checked: "x"
            unchecked: " "
          paging:
            normal: "*"
            selected: "_"
        term: "xterm-256color"
    YAML

    begin
      pid = fork do
        exec bin/"wtfutil", "--config=#{testconfig}"
      end
    ensure
      Process.kill("HUP", pid)
    end
  end
end
