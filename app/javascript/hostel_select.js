const bindDynamicHostelSelect = () => {
  const collegeSelect = document.getElementById("user_college_id")
  const hostelSelect = document.getElementById("user_hostel_id")

  if (!collegeSelect || !hostelSelect || hostelSelect.dataset.dynamicHostelBound === "true") return
  hostelSelect.dataset.dynamicHostelBound = "true"

  const optionsByCollege = JSON.parse(hostelSelect.dataset.hostelOptionsByCollege || "{}")
  const blankLabel = hostelSelect.dataset.dynamicHostelPlaceholder || "Select hostel"

  const renderHostelOptions = () => {
    const selectedCollegeId = collegeSelect.value
    const previousValue = hostelSelect.value
    const fragment = document.createDocumentFragment()

    fragment.appendChild(new Option(blankLabel, ""))

    if (selectedCollegeId && optionsByCollege[selectedCollegeId]) {
      const collegeLabel = collegeSelect.options[collegeSelect.selectedIndex]?.text || "Selected College"
      const collegeGroup = document.createElement("optgroup")
      collegeGroup.label = collegeLabel
      optionsByCollege[selectedCollegeId].forEach(([name, id]) => {
        collegeGroup.appendChild(new Option(name, id))
      })
      fragment.appendChild(collegeGroup)
    }

    if (optionsByCollege.university && optionsByCollege.university.length > 0) {
      const universityGroup = document.createElement("optgroup")
      universityGroup.label = "University Accommodations"
      optionsByCollege.university.forEach(([name, id]) => {
        universityGroup.appendChild(new Option(name, id))
      })
      fragment.appendChild(universityGroup)
    }

    hostelSelect.replaceChildren(fragment)
    if ([...hostelSelect.options].some((option) => option.value === previousValue)) {
      hostelSelect.value = previousValue
    }
  }

  collegeSelect.addEventListener("change", renderHostelOptions)
  renderHostelOptions()
}

document.addEventListener("turbo:load", bindDynamicHostelSelect)
