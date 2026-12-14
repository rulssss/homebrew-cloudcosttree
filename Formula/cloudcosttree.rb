class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.39/cloudcosttree-darwin-arm64"
      sha256 "bb7b1aa7124cd8bcc051369c05b710dd988dc8bbc888f71f671b50697d4c4602"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.39/cloudcosttree-darwin-amd64"
      sha256 "6ac840aa79689e000c4a2fe3dd056235ae4043be8a3dc6749cd7ce4af34882a5"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.39/cloudcosttree-linux-arm64"
      sha256 "3abcdd7969e9d4dbaf88c5949492d6edc46b2055b4e062457da5669d1e005159"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.39/cloudcosttree-linux-amd64"
      sha256 "92c21dc47c2ab0efeeaa41f96a0e0febe133eb581dc4c90a648d5fb491758458"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.39/prices.json"
    sha256 "acb1e39c609e932a29324c2a42b2e7f5d5db44174264f80477a472917013fb1c"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
