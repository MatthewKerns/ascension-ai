import type { Metadata } from 'next'
import { Inter } from 'next/font/google'
import '@/styles/globals.css'

const inter = Inter({
  subsets: ['latin'],
  display: 'swap',
  preload: true,
})

export const metadata: Metadata = {
  title: {
    default: 'Ascension AI - Intelligent Automation Solutions',
    template: '%s | Ascension AI',
  },
  description: 'Transform your business with cutting-edge AI automation. Reduce costs, boost efficiency, and accelerate growth with our intelligent chat agents, voice agents, and AI consulting services.',
  keywords: ['AI automation', 'artificial intelligence', 'chatbots', 'voice agents', 'business automation', 'AI consulting', 'machine learning'],
  authors: [{ name: 'Ascension AI' }],
  creator: 'Ascension AI',
  openGraph: {
    type: 'website',
    locale: 'en_US',
    url: 'https://ascension-ai.net',
    title: 'Ascension AI - Intelligent Automation Solutions',
    description: 'Transform your business with cutting-edge AI automation solutions.',
    siteName: 'Ascension AI',
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Ascension AI - Intelligent Automation Solutions',
    description: 'Transform your business with cutting-edge AI automation solutions.',
  },
  robots: {
    index: true,
    follow: true,
    googleBot: {
      index: true,
      follow: true,
      'max-video-preview': -1,
      'max-image-preview': 'large',
      'max-snippet': -1,
    },
  },
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en" className="scroll-smooth">
      <head>
        <link rel="icon" href="/favicon.ico" />
      </head>
      <body className={inter.className} style={{ display: 'flex', minHeight: '100vh', flexDirection: 'column' }}>
        {children}
      </body>
    </html>
  )
}