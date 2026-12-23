class MailDeduplicate < Formula
  include Language::Python::Virtualenv

  desc "CLI to deduplicate mails from mail boxes"
  homepage "https://kdeldycke.github.io/mail-deduplicate/"
  url "https://files.pythonhosted.org/packages/05/ed/d275eff89e5b62a5297c069f7aaba0aaa213a08f1412d67bc6032f413423/mail_deduplicate-9.7.2.tar.gz"
  sha256 "048fccdfc1ca999a091ac27e2697ea58f8ce86d2741d26eb56ccd6cbbc4eadaa"
  license "GPL-2.0-or-later"
  revision 1
  head "https://github.com/kdeldycke/mail-deduplicate.git", branch: "main"

  bottle do
    manifest_sha256 "0db4106d4d832c8105c6911c3fe4c93d0d5082cafdc47dc734f3bb50e6efa47d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "127c3d859765d405d6a8617fb00681bcc9d6345759a9ba4bf70a24089fb25c5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "15324f097b3c3b4139b0786d12e1f4889e5f54b2aab0fe1a1daeac4a4dcad20f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55da8ab8dd6d97f796452d8a0661a5de57da9ed0f41f9c4a52ca75896f9ce940"
    sha256 cellar: :any,                 arm64_linux:       "e3a5fcf92c03b8bc08ab2120cca65a6a596922661b1d0d378ea00c9c2a7e32cf"
    sha256 cellar: :any,                 x86_64_linux:      "6904ba1ec56d5f92cef25c3ac014f0dc1b5fdb51731d425ac9626d3701a85f46"
  end

  depends_on "rust" => :build # for click_extra > uv_build
  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "python@3.15"

  pypi_packages exclude_packages: "certifi"

  resource "bracex" do
    url "https://files.pythonhosted.org/packages/e5/26/46723beea0b22496e0f7aa45652d931ee6fcbe4b50b48b9ce5a5eeb30914/bracex-3.4.tar.gz"
    sha256 "97b698bd66691da354db9b8886070376ca7d42b104de2b520c67d251eeffbff8"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "click-extra" do
    url "https://files.pythonhosted.org/packages/fa/c9/9df67fdca51e3bf6492d1052498fd1dddc72ba5c79d49109294f7b4c2e52/click_extra-10.6.0.tar.gz"
    sha256 "441dbec809c19536250adb1a27e7c0d697fff00d85ef498ba505112d4aca8ed7"
  end

  resource "cloup" do
    url "https://files.pythonhosted.org/packages/15/97/330a4dc3bb69cfee6a2934e74e67fc51c91edc730dc0d77f4d8f9cac7f5d/cloup-4.1.1.tar.gz"
    sha256 "2e498b1b0e6fcb9bada23ee321146d5388077ecd08eab0b4e63420accb4ea905"
  end

  resource "extra-platforms" do
    url "https://files.pythonhosted.org/packages/9d/b9/62e79fea96027c7a56adef1f3c590dbeb4e5ed80de987d50606389ad3e68/extra_platforms-15.1.0.tar.gz"
    sha256 "29487c0fa5e49f3204dbca7d365912abb3bd59a531bce95f64d79641380a79aa"
  end

  resource "tabulate" do
    url "https://files.pythonhosted.org/packages/46/58/8c37dea7bbf769b20d58e7ace7e5edfe65b849442b00ffcdd56be88697c6/tabulate-0.10.0.tar.gz"
    sha256 "e2cfde8f79420f6deeffdeda9aaec3b6bc5abce947655d17ac662b126e48a60d"
  end

  resource "tomlrt" do
    url "https://files.pythonhosted.org/packages/c5/0b/f1b180ba04da2ccbbabbe22166ae7a53be194d2b73245f176de13e6950ee/tomlrt-2.3.7.tar.gz"
    sha256 "0a76807a9acfc2a2cd3a8f295140902c3d6491af48459648a65967be7dc5ac1e"
  end

  resource "wcmatch" do
    url "https://files.pythonhosted.org/packages/73/4d/175fe4afa45e3dbdfdb7fb261f46b8061233e11f0251c09a3d08f14a0cf2/wcmatch-13.0.2.tar.gz"
    sha256 "d11f6f1990fdd1e789228af4149ad7967ba9cd8a1c94a2aba9fa7d68afdb12c2"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"mdedup", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdedup --version")

    (testpath/"test_mail1.eml").write <<~EOS
      From: sender1@example.com
      To: recipient@example.com
      Subject: Test Email 1

      This is a test email 1.
    EOS

    (testpath/"test_mail2.eml").write <<~EOS
      From: sender2@example.com
      To: recipient@example.com
      Subject: Test Email 2

      This is a test email 2.
    EOS

    # Run mail-deduplicate to check functionality
    output = shell_output("#{bin}/mdedup --dry-run " \
                          "--export=#{testpath}/deduped_mail.mbox test_mail1.eml test_mail2.eml 2>&1")
    assert_match "DRY RUN: would have Copied 2/2 mails", output
  end
end
