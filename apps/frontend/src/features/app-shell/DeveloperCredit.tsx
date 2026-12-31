import styles from './DeveloperCredit.module.css'

export default function DeveloperCredit() {
  return (
    <div className={styles.credit}>
      <a href="https://waguri.dev/" target="_blank" rel="noopener noreferrer">
        <svg width="15" height="17" aria-hidden="true" viewBox="30 14 140 154">
          <path fill="#53647b" d="M100 36C110 44 134 54 148 72C159 86 163 102 162 120C163 146 146 162 118 162H82C54 162 37 146 38 120C37 102 41 86 52 72C66 54 90 44 100 36Z"/>
          <g fill="#fff">
            <rect x="76" y="102" width="12" height="24"/>
            <rect x="112" y="102" width="12" height="24"/>
          </g>
          <path fill="none" stroke="#53647b" strokeWidth="7" d="M100.22 36.45 92.88 21.76M99.75 36.43 108.26 21.84"/>
        </svg>
        <span>Desenvolvido por <span className={styles.name}>waguri.dev</span></span>
      </a>
    </div>
  )
}
