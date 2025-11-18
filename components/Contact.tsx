'use client'

import { motion } from 'framer-motion'
import { useInView } from 'framer-motion'
import { useRef, useState } from 'react'

export default function Contact() {
  const ref = useRef(null)
  const isInView = useInView(ref, { once: true, amount: 0.3 })
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    company: '',
    message: '',
  })

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    // Handle form submission here
    console.log('Form submitted:', formData)
    // You would typically send this to your backend or email service
  }

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value,
    })
  }

  return (
    <section id="contact" className="py-24 sm:py-32" ref={ref}>
      <div className="mx-auto max-w-7xl px-6 lg:px-8">
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={isInView ? { opacity: 1, y: 0 } : { opacity: 0, y: 20 }}
          transition={{ duration: 0.5 }}
          className="mx-auto max-w-2xl text-center"
        >
          <h2 className="text-base font-semibold leading-7 text-accent">Contact Us</h2>
          <p className="mt-2 text-3xl font-bold tracking-tight text-text sm:text-4xl">
            Ready to Transform Your Business?
          </p>
          <p className="mt-6 text-lg leading-8 text-text-muted">
            Schedule your free AI audit consultation and discover how automation can revolutionize your operations.
          </p>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, y: 40 }}
          animate={isInView ? { opacity: 1, y: 0 } : { opacity: 0, y: 40 }}
          transition={{ duration: 0.5, delay: 0.2 }}
          className="mx-auto mt-16 max-w-xl"
        >
          <form onSubmit={handleSubmit} className="space-y-6">
            <div className="grid grid-cols-1 gap-6 sm:grid-cols-2">
              <div>
                <label htmlFor="name" className="block text-sm font-semibold leading-6 text-text">
                  Name
                </label>
                <input
                  type="text"
                  name="name"
                  id="name"
                  required
                  value={formData.name}
                  onChange={handleChange}
                  className="mt-2.5 block w-full rounded-md bg-bg-secondary border border-border px-3.5 py-2 text-text shadow-sm placeholder:text-text-dim focus:bg-bg-tertiary focus:ring-2 focus:ring-inset focus:ring-accent"
                  placeholder="John Doe"
                />
              </div>
              <div>
                <label htmlFor="email" className="block text-sm font-semibold leading-6 text-text">
                  Email
                </label>
                <input
                  type="email"
                  name="email"
                  id="email"
                  required
                  value={formData.email}
                  onChange={handleChange}
                  className="mt-2.5 block w-full rounded-md bg-bg-secondary border border-border px-3.5 py-2 text-text shadow-sm placeholder:text-text-dim focus:bg-bg-tertiary focus:ring-2 focus:ring-inset focus:ring-accent"
                  placeholder="john@example.com"
                />
              </div>
            </div>

            <div>
              <label htmlFor="company" className="block text-sm font-semibold leading-6 text-text">
                Company
              </label>
              <input
                type="text"
                name="company"
                id="company"
                value={formData.company}
                onChange={handleChange}
                className="mt-2.5 block w-full rounded-md bg-bg-secondary border border-border px-3.5 py-2 text-text shadow-sm placeholder:text-text-dim focus:bg-bg-tertiary focus:ring-2 focus:ring-inset focus:ring-accent"
                placeholder="Acme Corp"
              />
            </div>

            <div>
              <label htmlFor="message" className="block text-sm font-semibold leading-6 text-text">
                Message
              </label>
              <textarea
                name="message"
                id="message"
                rows={4}
                required
                value={formData.message}
                onChange={handleChange}
                className="mt-2.5 block w-full rounded-md bg-bg-secondary border border-border px-3.5 py-2 text-text shadow-sm placeholder:text-text-dim focus:bg-bg-tertiary focus:ring-2 focus:ring-inset focus:ring-accent"
                placeholder="Tell us about your automation needs..."
              />
            </div>

            <div className="mt-8">
              <button
                type="submit"
                className="btn-primary w-full justify-center"
              >
                Send Message
              </button>
            </div>
          </form>

          <div className="mt-10 text-center">
            <p className="text-text-muted">
              Or email us directly at{' '}
              <a href="mailto:info@ascension-ai.net" className="text-accent hover:text-accent-light">
                info@ascension-ai.net
              </a>
            </p>
          </div>
        </motion.div>
      </div>
    </section>
  )
}