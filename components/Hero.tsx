'use client'

import { motion } from 'framer-motion'
import Link from 'next/link'

const containerVariants = {
  hidden: { opacity: 0 },
  visible: {
    opacity: 1,
    transition: {
      staggerChildren: 0.2,
    },
  },
}

const itemVariants = {
  hidden: { opacity: 0, y: 20 },
  visible: {
    opacity: 1,
    y: 0,
    transition: {
      duration: 0.5,
    },
  },
}

export default function Hero() {
  return (
    <section id="home" className="relative min-h-screen flex items-center justify-center overflow-hidden pt-20">
      {/* Background gradient effects */}
      <div className="absolute inset-0 gradient-bg" />

      {/* Animated gradient orbs */}
      <div className="absolute inset-0 overflow-hidden">
        <div className="absolute -top-40 -right-40 h-80 w-80 rounded-full bg-accent/20 blur-3xl animate-float" />
        <div className="absolute -bottom-40 -left-40 h-80 w-80 rounded-full bg-accent-purple/20 blur-3xl animate-float" style={{ animationDelay: '3s' }} />
      </div>

      <motion.div
        variants={containerVariants}
        initial="hidden"
        animate="visible"
        className="relative mx-auto max-w-7xl px-6 py-20 lg:px-8"
      >
        <div className="text-center">
          <motion.div variants={itemVariants} className="mb-8">
            <span className="inline-block rounded-full bg-accent/10 px-4 py-1.5 text-sm font-medium text-accent">
              The Future of Business Automation
            </span>
          </motion.div>

          <motion.h1
            variants={itemVariants}
            className="text-5xl font-bold tracking-tight text-text sm:text-6xl lg:text-7xl"
          >
            The AI shift is here.
            <br />
            <span className="gradient-text">Early adopters win.</span>
          </motion.h1>

          <motion.p
            variants={itemVariants}
            className="mx-auto mt-6 max-w-2xl text-lg leading-8 text-text-muted"
          >
            Transform your business with intelligent automation. We help companies save time, cut costs, and accelerate growth using cutting-edge AI agents and automation tools.
          </motion.p>

          <motion.div variants={itemVariants} className="mt-10 flex items-center justify-center gap-x-6">
            <Link href="#services" className="btn-primary">
              Explore Solutions
            </Link>
            <Link href="#contact" className="btn-secondary">
              Schedule AI Audit <span aria-hidden="true">→</span>
            </Link>
          </motion.div>

          <motion.div
            variants={itemVariants}
            className="mt-16 grid grid-cols-3 gap-8 text-center"
          >
            <div>
              <div className="text-3xl font-bold text-accent">80%</div>
              <div className="mt-2 text-sm text-text-muted">Cost Reduction</div>
            </div>
            <div>
              <div className="text-3xl font-bold text-accent">24/7</div>
              <div className="mt-2 text-sm text-text-muted">Availability</div>
            </div>
            <div>
              <div className="text-3xl font-bold text-accent">10x</div>
              <div className="mt-2 text-sm text-text-muted">Efficiency Boost</div>
            </div>
          </motion.div>
        </div>
      </motion.div>
    </section>
  )
}