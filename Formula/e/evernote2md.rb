class Evernote2md < Formula
  desc "Convert Evernote .enex file to Markdown"
  homepage "https://github.com/wormi4ok/evernote2md"
  url "https://github.com/wormi4ok/evernote2md/archive/refs/tags/v0.23.1.tar.gz"
  sha256 "803313cf37aaec8adcbd714128ffb9242796173b849de7a51ded3e6220ff895c"
  license "MIT"
  head "https://github.com/wormi4ok/evernote2md.git", branch: "master"

  bottle do
    manifest_sha256 "91489f13eff2e6118179bdd8ec3282d0e20bdf68cc109052fba3a84df93114a0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ac7a19982998fc35c9786876e02fbf5fa8493e09c0ce9661854aade52341140f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac7a19982998fc35c9786876e02fbf5fa8493e09c0ce9661854aade52341140f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac7a19982998fc35c9786876e02fbf5fa8493e09c0ce9661854aade52341140f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c04db2f2b782291d43491400c283fa86782a96be2b9ba9ee8c45d46e1bfd939d"
    sha256 cellar: :any,                 x86_64_linux:      "1a566dad61d569c9a3cd5b1af11eae1058d6af3ab02d656571a54d00d08cce8e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    (testpath/"export.enex").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE en-export SYSTEM "http://xml.evernote.com/pub/evernote-export3.dtd">
      <en-export>
        <note>
          <title>Test</title>
          <content>
            <![CDATA[<?xml version="1.0" encoding="UTF-8" standalone="no"?>
      <!DOCTYPE en-note SYSTEM "http://xml.evernote.com/pub/enml2.dtd"><en-note><div><br /></div></en-note>]]>
          </content>
        </note>
      </en-export>
    XML
    system bin/"evernote2md", "export.enex"
    assert_path_exists testpath/"notes/Test.md"
  end
end
